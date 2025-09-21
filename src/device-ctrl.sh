#!/bin/sh

x11_laptop_keyboard_ctrl()
{
    keyboard_descriptor=/tmp/keyboard-descriptor
    action=$1

    if test ! -f $keyboard_descriptor
    then
	xinput list \
	    | grep 'AT Translated Set 2 keyboard' \
	    | sed -e 's/^.*id=\([0-9]\+\).*slave.*\([0-9]\+\).*/\1:\2/' \
	    > $keyboard_descriptor
    fi

    kbid=`cut -d : -f 1 < $keyboard_descriptor`

    case $action in
	off)
	    xinput float $kbid
	    ;;
	on)
	    master=`cut -d : -f 2 < $keyboard_descriptor`
	    xinput reattach $kbid $master
	    ;;
	*)
	    script_name=`basename $0`
	    printf "Usage:\n\t${script_name} laptop-keyboard <on|off>\n" > /dev/stderr
	    ;;
    esac
}

x11_run() {
    device=$1
    shift

    case $device in
	laptop-keyboard)
	    x11_laptop_keyboard_ctrl $@
	;;

	*)
	    script_name=`basename $0`
	    echo "Unsupported device: $device" 2> /dev/stderr
	    printf "Usage:\n\t${script_name} DEVICE <on|off>\n" > /dev/stderr
	    exit 1
	;;
    esac
}

# Main
case $XDG_SESSION_TYPE in
    x11)
	x11_run $@
	;;
    *)
	echo Currently only X11 is supported 2> /dev/stderr
	exit 1
	;;
esac
	
