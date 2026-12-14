Name:       harbour-tagesschau
Summary:    Inoffizieller tagesschau-Client
Version:    0.2.0
Release:    1
License:    WTFPL
URL:        https://github.com/Nokius/harbour-tagesschau
Source0:    %{name}-%{version}.tar.bz2
Requires:   sailfishsilica-qt5 >= 0.10.9
Requires:   qt5-qtdeclarative-import-xmllistmodel
Requires:   qt5-qtmultimedia
Requires:   nemo-qml-plugin-keepalive
BuildRequires:  pkgconfig(sailfishapp) >= 1.0.2
BuildRequires:  pkgconfig(Qt5Core)
BuildRequires:  pkgconfig(Qt5Qml)
BuildRequires:  pkgconfig(Qt5Quick)
BuildRequires:  desktop-file-utils

%description
Inoffizielle tagesschau-App für Sailfish OS: Nachrichtenüberblick, Rubriken,
Regionalnachrichten, Artikel, Videos und Podcasts über die öffentliche
tagesschau-API. Nicht verbunden mit ARD-aktuell.

%prep
%setup -q -n %{name}-%{version}

%build
%qmake5 VERSION=%{version}
%make_build

%install
%qmake5_install

desktop-file-install --delete-original \
  --dir %{buildroot}%{_datadir}/applications \
  %{buildroot}%{_datadir}/applications/*.desktop

%files
%defattr(-,root,root,-)
%{_bindir}/%{name}
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
