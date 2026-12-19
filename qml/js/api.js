.pragma library

// Shared helpers for the public tagesschau API (https://www.tagesschau.de/api2u/).
// Note: QML's XMLHttpRequest (Qt 5.6) does not follow redirects, so all URLs
// must be used exactly as the API expects them (no trailing slashes).
// ES5 only: Sailfish OS ships Qt 5.6 whose JS engine lacks ES6 syntax.

var BASE = "https://www.tagesschau.de/api2u/"

// Region ids as used by the api2u "regions" parameter.
var REGIONS = [
    "Baden-Württemberg", "Bayern", "Berlin", "Brandenburg", "Bremen",
    "Hamburg", "Hessen", "Mecklenburg-Vorpommern", "Niedersachsen",
    "Nordrhein-Westfalen", "Rheinland-Pfalz", "Saarland", "Sachsen",
    "Sachsen-Anhalt", "Schleswig-Holstein", "Thüringen"
]

var PODCASTS = [
    { name: "tagesschau in 100 Sekunden",
      url: "https://www.tagesschau.de/multimedia/sendung/tagesschau_in_100_sekunden/podcast-ts100-audio-100~podcast.xml" },
    { name: "tagesschau 20 Uhr",
      url: "https://www.tagesschau.de/multimedia/sendung/tagesschau_20_uhr/podcast-ts2000-audio-100~podcast.xml" },
    { name: "tagesthemen",
      url: "https://www.tagesschau.de/multimedia/sendung/tagesthemen/podcast-tt-audio-100~podcast.xml" }
]

function homepageUrl() { return BASE + "homepage" }
function ressortUrl(ressort) { return BASE + "news?ressort=" + encodeURIComponent(ressort) }
function regionUrl(regionId) { return BASE + "news?regions=" + regionId }
function channelsUrl() { return BASE + "channels" }
function searchUrl(query) { return "https://tagesschau.de/api4/search/?searchText=" + encodeURIComponent(query) }

// GET + JSON.parse. Calls onSuccess(data) or onError(message).
function getJson(url, onSuccess, onError) {
    var xhr = new XMLHttpRequest()
    var done = false
    function fail(msg) {
        if (done) return
        done = true
        if (onError) onError(msg)
    }
    xhr.onreadystatechange = function() {
        if (xhr.readyState !== XMLHttpRequest.DONE || done) return
        if (xhr.status !== 200) {
            fail(xhr.status ? "Serverfehler (HTTP " + xhr.status + ")" : "Keine Verbindung")
            return
        }
        var data
        try {
            data = JSON.parse(xhr.responseText)
        } catch (e) {
            fail("Ungültige Antwort vom Server")
            return
        }
        done = true
        onSuccess(data)
    }
    // NOTE: Qt 5.6's QML XMLHttpRequest has NO setTimeout()/timeout option.
    // Do not add one here -- calling it throws before send() and breaks every
    // request. A failed or refused connection still surfaces via status 0.
    xhr.open("GET", url)
    xhr.send()
    return xhr
}

// Pick the smallest image variant of the given ratio ("16x9" or "1x1")
// that is at least minWidth pixels wide; fall back to the largest one.
function imageUrl(image, ratio, minWidth) {
    if (!image || !image.imageVariants) return ""
    var variants = image.imageVariants
    var best = "", bestWidth = 0, largest = "", largestWidth = 0
    for (var key in variants) {
        var parts = key.split("-")
        if (parts[0] !== ratio) continue
        var w = parseInt(parts[1], 10)
        if (isNaN(w)) continue
        if (w > largestWidth) { largestWidth = w; largest = variants[key] }
        if (w >= minWidth && (bestWidth === 0 || w < bestWidth)) { bestWidth = w; best = variants[key] }
    }
    return best || largest
}

function pad(n) { return n < 10 ? "0" + n : "" + n }

// "2026-12-09T10:31:22.040+01:00" -> "09.12.2026, 10:31"
function formatDate(iso) {
    if (!iso) return ""
    var d = new Date(iso)
    if (isNaN(d.getTime())) return ""
    return pad(d.getDate()) + "." + pad(d.getMonth() + 1) + "." + d.getFullYear()
            + ", " + pad(d.getHours()) + ":" + pad(d.getMinutes())
}

// Article HTML -> subset understood by Text.StyledText.
function cleanHtml(html) {
    if (!html) return ""
    return html
        .replace(/<(\/?)em>/g, "<$1i>")
        .replace(/<h2>/g, "").replace(/<\/h2>/g, "")
        .replace(/ type="(intern|extern)"/g, "")
}

// Internal article links point to api2u JSON documents.
function isApiLink(url) {
    return url && url.indexOf(BASE) === 0 && /\.json(\?.*)?$/.test(url)
}

// Preferred progressive stream for a video item; HLS as fallback (livestream).
function videoStream(streams) {
    if (!streams) return ""
    return streams.h264m || streams.h264s || streams.h264xl || streams.adaptivestreaming || ""
}

// Normalise a news/video/channel item into a flat object for list delegates.
function toTeaser(item) {
    var type = item.type || "story"
    return {
        type: type,
        title: item.title || "",
        topline: item.topline || "",
        firstSentence: item.firstSentence || "",
        date: formatDate(item.date),
        image: imageUrl(item.teaserImage, "16x9", 640),
        details: item.details || "",
        // "webview" items (e.g. Unwetterkarte) only exist as web pages
        shareURL: (type === "webview" ? item.detailsweb || item.shareURL
                                      : item.shareURL || item.detailsweb) || "",
        stream: type === "video" ? videoStream(item.streams) : "",
        breakingNews: !!item.breakingNews
    }
}

function toTeasers(items) {
    var result = []
    if (!items) return result
    for (var i = 0; i < items.length; i++) result.push(toTeaser(items[i]))
    return result
}

// Normalise a search result item into a flat object for list delegates.
function toSearchResult(item) {
    return {
        type: "story",
        title: item.title || "",
        topline: item.topline || "",
        firstSentence: item.firstSentence || item.teaserText || "",
        date: formatDate(item.date),
        image: imageUrl(item.teaserImage, "16x9", 640),
        details: item.details || "",
        shareURL: item.shareURL || item.detailsweb || "",
        stream: item.type === "video" ? videoStream(item.streams) : "",
        breakingNews: !!item.breakingNews
    }
}

function toSearchResults(items) {
    var result = []
    if (!items) return result
    for (var i = 0; i < items.length; i++) result.push(toSearchResult(items[i]))
    return result
}

// Bookmark storage using QSettings (Qt.labs.settings).
// PROVEN on device (build 86d7bf1): the Settings object must be created with
// a parent QML object, otherwise the component cannot be instantiated. All
// call sites pass the root window (app) as anchor so every page and delegate
// shares ONE settings scope and therefore one bookmark list.
//
// CRITICAL: all operations must reuse a SINGLE Settings instance. QSettings
// keeps an in-memory cache and only flushes it to disk on sync()/destruction.
// Creating a fresh Settings per call (Qt.createQmlObject) made save() write
// into one cache while load()/isBookmarked() read another (stale, from disk),
// so freshly added favorites never showed up. The instance is cached per
// anchor; mutations sync() so persistence also survives a force-kill.
// The ONE instance lives on the shared root object (anchor.bookmarkStore),
// NOT in a module-local variable. QML modules have a per-file JS scope, so a
// module-local "cached" var is a different object in every file -- exactly
// the bug that kept saved favourites invisible to the Favourites page.
function bookmarkKey(id) { return "bookmarks/" + id }
function bookmarkSettings(anchor) {
    if (anchor && anchor.bookmarkStore) return anchor.bookmarkStore
    if (anchor) {
        anchor.bookmarkStore = Qt.createQmlObject("import Qt.labs.settings 1.0; Settings {}", anchor)
        return anchor.bookmarkStore
    }
    return null
}
function loadBookmarks(anchor) {
    var bookmarks = []
    var settings = bookmarkSettings(anchor)
    if (!settings) return bookmarks
    var keys = settings.allKeys()
    for (var i = 0; i < keys.length; i++) {
        if (keys[i].indexOf("bookmarks/") === 0) {
            try {
                var data = JSON.parse(settings.value(keys[i]))
                bookmarks.push(data)
            } catch (e) {
                console.log("Failed to parse bookmark:", keys[i])
            }
        }
    }
    return bookmarks
}
function saveBookmark(teaser, anchor) {
    if (!teaser || !teaser.shareURL) return false
    var settings = bookmarkSettings(anchor)
    if (!settings) return false
    settings.setValue(bookmarkKey(teaser.shareURL), JSON.stringify(teaser))
    settings.sync()
    return true
}
function removeBookmark(teaser, anchor) {
    if (!teaser || !teaser.shareURL) return false
    var settings = bookmarkSettings(anchor)
    if (!settings) return false
    settings.remove(bookmarkKey(teaser.shareURL))
    settings.sync()
    return true
}
function clearBookmarks(anchor) {
    var settings = bookmarkSettings(anchor)
    if (!settings) return false
    var keys = settings.allKeys()
    for (var i = 0; i < keys.length; i++) {
        if (keys[i].indexOf("bookmarks/") === 0) settings.remove(keys[i])
    }
    settings.sync()
    return true
}
function isBookmarked(teaser, anchor) {
    if (!teaser || !teaser.shareURL) return false
    var settings = bookmarkSettings(anchor)
    if (!settings) return false
    return settings.contains(bookmarkKey(teaser.shareURL))
}

// Normalise the "content" array of a details document into render blocks:
// { kind: "text"|"headline"|"quote"|"box"|"gallery"|"video"|"audio"|"related"|"embed", ... }
function toBlocks(content) {
    var blocks = []
    if (!content) return blocks
    for (var i = 0; i < content.length; i++) {
        var c = content[i]
        switch (c.type) {
        case "text":
            blocks.push({ kind: "text", text: cleanHtml(c.value) })
            break
        case "headline":
            blocks.push({ kind: "headline", text: cleanHtml(c.value) })
            break
        case "quotation":
            if (c.quotation) blocks.push({ kind: "quote", text: c.quotation.text || "" })
            break
        case "box":
            if (c.box) blocks.push({
                kind: "box",
                title: c.box.title || "",
                subtitle: c.box.subtitle || "",
                text: cleanHtml(c.box.text || ""),
                image: imageUrl(c.box.image, "16x9", 640),
                link: cleanHtml(c.box.link || "")
            })
            break
        case "image_gallery":
            var images = []
            var g = c.gallery || []
            for (var j = 0; j < g.length; j++) images.push({
                url: imageUrl(g[j], "16x9", 960),
                title: g[j].title || g[j].alttext || "",
                copyright: g[j].copyright || ""
            })
            if (images.length) blocks.push({ kind: "gallery", images: images })
            break
        case "video":
            if (c.video) blocks.push({
                kind: "video",
                title: c.video.title || "",
                image: imageUrl(c.video.teaserImage, "16x9", 640),
                stream: videoStream(c.video.streams)
            })
            break
        case "audio":
            blocks.push({
                kind: "audio",
                title: c.title || "",
                text: c.text || "",
                image: imageUrl(c.teaserImage, "16x9", 640),
                stream: c.stream || ""
            })
            break
        case "related":
            var rel = toTeasers(c.related)
            if (rel.length) blocks.push({ kind: "related", items: rel })
            break
        case "htmlEmbed":
            if (c.htmlEmbed && c.htmlEmbed.url) blocks.push({ kind: "embed", url: c.htmlEmbed.url })
            break
        }
    }
    return blocks
}

// Normalise a details document into { title, topline, date, image, shareURL, blocks }.
function toArticle(data) {
    var blocks = toBlocks(data.content)
    // Lead video of a story, or a pure video document without content.
    var lead = data.video || (data.streams ? data : null)
    if (lead) {
        var stream = videoStream(lead.streams)
        var known = false
        for (var i = 0; i < blocks.length; i++)
            if (blocks[i].kind === "video" && blocks[i].stream === stream) known = true
        if (stream && !known) blocks.unshift({
            kind: "video",
            title: lead.title || "",
            image: imageUrl(lead.teaserImage, "16x9", 640),
            stream: stream
        })
    }
    return {
        title: data.title || "",
        topline: data.topline || "",
        date: formatDate(data.date),
        image: lead ? "" : imageUrl(data.teaserImage, "16x9", 960),
        imageCopyright: (!lead && data.teaserImage && data.teaserImage.copyright) || "",
        shareURL: data.shareURL || data.detailsweb || "",
        blocks: blocks
    }
}
