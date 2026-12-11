# ChoutesOS: the launcher names of the everyday applications (Photos, Music, ...) come first.
# Made by /usr/lib/choutes/app-names; see there.
case ":${XDG_DATA_DIRS:-}:" in
  *:/var/lib/choutes/app-names:*) ;;
  *) export XDG_DATA_DIRS="/var/lib/choutes/app-names:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" ;;
esac
