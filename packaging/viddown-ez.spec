Name:           viddown-ez
Version:        1.0.0
Release:        1%{?dist}
Summary:        Simple URL video downloader
License:        MIT
URL:            https://github.com/UltraMagnus69r/viddown-ez
Source0:        %{name}-%{version}.tar.gz
BuildArch:      noarch
Requires:       python3
Requires:       python3-tkinter
Requires:       yt-dlp
Requires:       ffmpeg-free

%description
VidDown EZ is a small desktop tool. Paste a video URL, choose a destination
folder, and download with yt-dlp. ffmpeg is used to merge audio and video.

%prep
%setup -q

%build

%install
rm -rf %{buildroot}
install -d %{buildroot}%{_bindir}
install -d %{buildroot}%{_datadir}/viddown-ez
install -d %{buildroot}%{_datadir}/applications
install -d %{buildroot}%{_datadir}/icons/hicolor/scalable/apps
install -m 755 bin/viddown-ez %{buildroot}%{_bindir}/viddown-ez
cp -a viddown_ez %{buildroot}%{_datadir}/viddown-ez/
find %{buildroot}%{_datadir}/viddown-ez -name '__pycache__' -type d -exec rm -rf {} +
install -m 644 share/applications/viddown-ez.desktop %{buildroot}%{_datadir}/applications/viddown-ez.desktop
install -m 644 share/icons/viddown-ez.svg %{buildroot}%{_datadir}/icons/hicolor/scalable/apps/viddown-ez.svg

%files
%license LICENSE
%doc README.md
%{_bindir}/viddown-ez
%{_datadir}/viddown-ez
%{_datadir}/applications/viddown-ez.desktop
%{_datadir}/icons/hicolor/scalable/apps/viddown-ez.svg

%changelog
* Wed Dec 30 2026 VidDown EZ <viddown-ez@localhost> - 1.0.0-1
- First release
