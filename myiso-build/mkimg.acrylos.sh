profile_acrylos() {
	profile_standard
	profile_abbrev="acrylos"
	title="AcrylOS"
	desc="A minimal Alpine live ISO with a blank Sway Wayland desktop."
	image_name="AcrylOS"
	kernel_addons=
	apks="$apks sway swaybg wayland seatd seatd-openrc"
	apkovl="genapkovl-acrylos.sh"
	hostname="acrylos"
}
