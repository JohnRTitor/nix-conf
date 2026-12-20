{ pkgs }:

pkgs.writeShellApplication {
  name = "random-border-colors";

  text = ''
    set -euo pipefail

    usage() {
     cat <<EOF
    Usage: random-border-colors [OPTIONS]

    Randomize Hyprland window border colors.

    Options:
      --all       Randomize both active and inactive borders.
      -h, --help  Show this help message.
    EOF
    }

    RANDOMIZE_ALL=false

    while [[ $# -gt 0 ]]; do
        case "$1" in
        --all)
            RANDOMIZE_ALL=true
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage
            exit 1
            ;;
        esac
    done

    # Hue-ordered rainbow; each gradient is a random 10-color slice of this wheel.
    RAINBOW=(
        "ff0000" "ff7f00" "ffff00" "7fff00"
        "00ff00" "00ff7f" "00ffff" "007fff"
        "0000ff" "7f00ff" "ff00ff" "ff007f"
    )
    GRADIENT_LENGTH=10

    build_gradient() {
        local offset=$((RANDOM % ''${#RAINBOW[@]}))
        local count=''${#RAINBOW[@]}

        printf '{ colors = { '

        for ((i = 0; i < GRADIENT_LENGTH; i++)); do
            local index=$(((offset + i) % count))
            printf '"0xff%s"' "''${RAINBOW[index]}"

            if ((i < GRADIENT_LENGTH - 1)); then
                printf ', '
            fi
        done

        printf ' }, angle = 270 }'
    }

    ACTIVE_BORDER="$(build_gradient)"

    CONFIG="
    hl.config({
        general = {
        col = {
            active_border = $ACTIVE_BORDER,"

    if [[ "$RANDOMIZE_ALL" == true ]]; then
        INACTIVE_BORDER="$(build_gradient)"

        CONFIG+="
            inactive_border = $INACTIVE_BORDER,"
    fi

    CONFIG+="
        }
        }
    })
    "

    hyprctl eval "$CONFIG"
  '';
}
