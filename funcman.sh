# This is the start of my script.
# This is the start of my script.
# This is the start of my script.

# This shows what folder funcman manages.
FUNCMAN_DIR="$HOME/Documents/funcman"

# This is the start of the funcman tool.
# This is the start of the funcman tool.
# This is the start of the funcman tool.

# This is funcman
funcman() {

    # This specifies that "action" means the first thing you type after funcman.
    local action="$1"

    # This specifies that the second thing after you type funcman is the name.
    local name="$2"

    # This specifies that the third thing after you type funcman is the new name.
    local new_name="$3"

    # This looks for some stuff you could have typed for the action.
    case "$action" in

# This is the funcman command
# This is the funcman command
# This is the funcman command

        # This one describes what funcman is
        "")
            echo "The funcman function is a custom Function Manager."
            echo "It lets you keep aliases and functions as indevidual files."
            echo "Use funcman help to see the avalable commands."
            ;;

# This is the funcman help command
# This is the funcman help command
# This is the funcman help command

        # This one shows you all the commands you can do
        help)
            echo ""
            echo "Base Commands:"
            echo "funcman"
            echo "funcman help"
            echo "funcman list"
            echo "funcman view/show <name>"
            echo ""
            echo "Management Commands:"
            echo "funcman add <name>"
            echo "funcman enable <name>"
            echo "funcman disable <name>"
            echo "funcman delete <name>"
            echo "funcman rename <name>"
            echo "funcman edit <name>"
            echo ""
            echo "Aditional Commands:"
            echo ""
            ;;

# This is the funcman list command
# This is the funcman list command
# This is the funcman list command

        # This one shows all the files in your folder
        list)
            (
                # This helps it if the folder is empty
                shopt -s nullglob

                # This makes sure you have a folder there
                mkdir -p "$FUNCMAN_DIR"

                # This lists all the active files
                echo "Enabled:"
                for file_e in "$FUNCMAN_DIR"/*.sh; do
                    basename "$file_e" .sh
                done

                # This lists all the inactive files
                echo "Disabled:"
                for file_d in "$FUNCMAN_DIR"/*.disabled; do
                    basename "$file_d" .disabled
                done
            )
            ;;

# This is the funcman add command
# This is the funcman add command
# This is the funcman add command

        # This adds a new file
        add)

            # This makes sure you put the name there
            if [ -z "$name" ]; then
                echo "Error: Remmber to put a name"
                return 1
            fi

            # This makes sure it doesn't have spaces and slashes and stuff
            if [[ ! "$name" =~ ^[a-zA-Z_][a-zA-Z0-9_-]*$ ]]; then
                echo "Error: Invalid name '$name' (use only letters, numbers, underscores, or hyphens)."
                return 1
            fi

            # This makes sure you have the folder
            mkdir -p "$FUNCMAN_DIR"
            local target_file="$FUNCMAN_DIR/$name.sh"


            # This makes sure that there isn't already something named that
            if [ -f "$FUNCMAN_DIR/$name.sh" ] || [ -f "$FUNCMAN_DIR/$name.disabled" ]; then
                echo "Error: '$name' already exists."
                return 1
            fi


            # This makes sure you don't name it something already taken
            if [ -n "$(type -t "$name" 2>/dev/null)" ]; then
                echo "Error: '$name' is already a system command or alias."
                return 1
            fi


            # This opens it in Xed
            xed --new-window --wait "$target_file"

            # This makes sure you don't leave an empty file behind
            if [ ! -s "$target_file" ]; then
                rm -f "$target_file"
                echo "Canceled: file was empty."
                return 1
            fi

            # This makes sure you don't make a typo
            if bash -n "$target_file"; then
                source "$target_file"
                echo "Added and loaded '$name'!"
            else
                echo "Syntax error in '$name.sh' — fix it before using."
                return 1
            fi
            ;;

# This is the funcman view command
# This is the funcman view command
# This is the funcman view command

        view|show)
            if [ -z "$name" ]; then
                echo "Error: Remember to put a name."
                return 1
            fi

            if [ -f "$FUNCMAN_DIR/$name.sh" ]; then
                cat "$FUNCMAN_DIR/$name.sh"
            elif [ -f "$FUNCMAN_DIR/$name.disabled" ]; then
                cat "$FUNCMAN_DIR/$name.disabled"
            else
                echo "Error: '$name' not found."
                return 1
            fi
            ;;

# This is the funcman disable command
# This is the funcman disable command
# This is the funcman disable command

        disable)
            # This makes sure you have a valid name
            if [ -z "$name" ]; then
                echo "Error: Remember to put a name."
                return 1
            fi

            # This renames the file
            if [ -f "$FUNCMAN_DIR/$name.sh" ]; then
                # Rename .sh to .disabled so it won't auto-load anymore
                mv "$FUNCMAN_DIR/$name.sh" "$FUNCMAN_DIR/$name.disabled"

                # This takes it out of your RAM
                unset -f "$name" 2>/dev/null
                unalias "$name" 2>/dev/null

                echo "Disabled '$name'."
            else
                echo "Error: Active command '$name' not found."
                return 1
            fi
            ;;

# This is the funcman enable command
# This is the funcman enable command
# This is the funcman enable command

        enable)
            # This makes sure you have a valid name
            if [ -z "$name" ]; then
                echo "Error: Remember to put a name."
                return 1
            fi

            # This renames it
            if [ -f "$FUNCMAN_DIR/$name.disabled" ]; then
                # This checks for typos
                if bash -n "$FUNCMAN_DIR/$name.disabled"; then
                    mv "$FUNCMAN_DIR/$name.disabled" "$FUNCMAN_DIR/$name.sh"
                    # This loads it into RAM
                    source "$FUNCMAN_DIR/$name.sh"
                    echo "Enabled and loaded '$name'!"
                else
                    echo "This name didn't work"
                    return 1
                fi
            else
                echo "Error: Disabled command '$name' not found."
                return 1
            fi
            ;;

# This is the funcman delete command
# This is the funcman delete command
# This is the funcman delete command

        delete)
            # This makes sure you have a name
            if [ -z "$name" ]; then
                echo "Error: Remember to put a name."
                return 1
            fi

            # This makes sure the file you want to delete is in the folder
            if [ -f "$FUNCMAN_DIR/$name.sh" ] || [ -f "$FUNCMAN_DIR/$name.disabled" ]; then
                read -r -p "Permanently delete '$name'? [y/N]: " confirm

                # This does the deleting
                if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
                    rm -f "$FUNCMAN_DIR/$name.sh" "$FUNCMAN_DIR/$name.disabled"
                    # This takes it out of RAM
                    unset -f "$name" 2>/dev/null
                    unalias "$name" 2>/dev/null
                    echo "Deleted '$name'."
                else
                    echo "Canceled."
                fi
            else
                echo "Error: '$name' not found."
                return 1
            fi
            ;;

# This is the funcman rename command
# This is the funcman rename command
# This is the funcman rename command

        rename)
            # This makes sure you put the old and new name
            if [ -z "$name" ] || [ -z "$new_name" ]; then
                echo "Error: Usage is 'funcman rename <old_name> <new_name>'."
                return 1
            fi

            # This makes sure the new name is open
            if [ -f "$FUNCMAN_DIR/$new_name.sh" ] || [ -f "$FUNCMAN_DIR/$new_name.disabled" ]; then
                echo "Error: '$new_name' already exists."
                return 1
            fi

            # Rename the file whether it is currently active (.sh) or disabled (.disabled)
            if [ -f "$FUNCMAN_DIR/$name.sh" ]; then
                mv "$FUNCMAN_DIR/$name.sh" "$FUNCMAN_DIR/$new_name.sh"


                # Updart RAM stuff
                unset -f "$name" 2>/dev/null
                unalias "$name" 2>/dev/null
                source "$FUNCMAN_DIR/$new_name.sh"

                echo "Renamed '$name' to '$new_name' (remember to update the name inside the file too!)."
            elif [ -f "$FUNCMAN_DIR/$name.disabled" ]; then
                mv "$FUNCMAN_DIR/$name.disabled" "$FUNCMAN_DIR/$new_name.disabled"
                echo "Renamed disabled command '$name' to '$new_name'."
            else
                echo "Error: '$name' not found."
                return 1
            fi
            ;;

#
#
#

        edit)
            # This makes sure you put a name
            if [ -z "$name" ]; then
                echo "Error: Remember to put a name."
                return 1
            fi

            local target_file=""
            local is_disabled=0

            # This sees if it is on or off
            if [ -f "$FUNCMAN_DIR/$name.sh" ]; then
                target_file="$FUNCMAN_DIR/$name.sh"
            elif [ -f "$FUNCMAN_DIR/$name.disabled" ]; then
                target_file="$FUNCMAN_DIR/$name.disabled"
                is_disabled=1
            else
                echo "Error: '$name' not found."
                return 1
            fi

            # This just opens it for you to edit
            xed --new-window --wait "$target_file"

            # This makes sure it works
            if bash -n "$target_file"; then
                if [ "$is_disabled" -eq 1 ]; then
                    echo "Saved disabled command '$name' (still disabled)."
                else
                    unset -f "$name" 2>/dev/null
                    unalias "$name" 2>/dev/null
                    source "$target_file"
                    echo "Saved and reloaded '$name'!"
                fi
            else
                echo "Syntax error in '$name' — changes were NOT loaded."
                return 1
            fi
            ;;

# End of actions
# End of actions
# End of actions

        # This one is what it says if it is something other than a real command.
        *)
            echo "stuff"
            echo "stuff"
            echo "stuff"
            ;;

    # This ends the looking for actions here.
    esac
}

# Function Grabber
# Function Grabber
# Function Grabber

if [ -d "$FUNCMAN_DIR" ]; then
    _funcman_old_nullglob=$(shopt -p nullglob)
    shopt -s nullglob

    for file in "$FUNCMAN_DIR"/*.sh; do
        if bash -n "$file" 2>/dev/null; then
            source "$file"
        else
            echo "Warning: $(basename "$file") has a syntax error and was skipped."
        fi
    done

    eval "$_funcman_old_nullglob"
    unset _funcman_old_nullglob
fi

