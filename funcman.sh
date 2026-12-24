# ==============================================================================
# funcman - Function Folder
# ==============================================================================

# This is the folder where funcman stores all your custom aliases and functions.
FUNCMAN_DIR="$HOME/Documents/funcman"

# ==============================================================================
# funcman - Function Manager
# ==============================================================================

funcman() {

    # This is the structure of your command: funcman <action> <name> <new_name>
    local action="$1"
    local name="$2"
    local new_name="$3"

    # These are all of the actions you can do with funcman
    case "$action" in

# ==============================================================================
# funcman - Base Commands
# ==============================================================================

# --- funcman ------------------------------------------------------------------
        "")
            echo "The funcman function is a custom Function Manager."
            echo "It lets you keep aliases and functions as indevidual files."
            echo "Use funcman help to see the avalable commands."
            ;;

# --- funcman help -------------------------------------------------------------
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

# --- funcman list -------------------------------------------------------------
        list)
            (
# --- prevents broken file name ---
                shopt -s nullglob

# --- verifies folder exists ---
                mkdir -p "$FUNCMAN_DIR"

# --- Lists all active files ---
                echo "Enabled:"
                for file_e in "$FUNCMAN_DIR"/*.sh; do
                    basename "$file_e" .sh
                done

# --- Lists all disabled files ---
                echo "Disabled:"
                for file_d in "$FUNCMAN_DIR"/*.disabled; do
                    basename "$file_d" .disabled
                done
            )
            ;;

# --- funcman view / funcman show ----------------------------------------------
        view|show)

# --- Verifies a name was given ---
            if [ -z "$name" ]; then
                echo "Error: Remember to put a name."
                return 1
            fi

# --- Shows you the contents of the file ---
            if [ -f "$FUNCMAN_DIR/$name.sh" ]; then
                cat "$FUNCMAN_DIR/$name.sh"
            elif [ -f "$FUNCMAN_DIR/$name.disabled" ]; then
                cat "$FUNCMAN_DIR/$name.disabled"
            else
                echo "Error: '$name' not found."
                return 1
            fi
            ;;

# ==============================================================================
# funcman - Management Commands
# ==============================================================================

# --- funcman add --------------------------------------------------------------
        add)

# --- Verifies a name was given ---
            if [ -z "$name" ]; then
                echo "Error: Remmber to put a name"
                return 1
            fi

# --- Verifies the name has no spaces or invalid characters ---
            if [[ ! "$name" =~ ^[a-zA-Z_][a-zA-Z0-9_-]*$ ]]; then
                echo "Error: Invalid name '$name' (use only letters, numbers, underscores, or hyphens)."
                return 1
            fi

# --- This makes sure the folder is avalable ---
            mkdir -p "$FUNCMAN_DIR"
            local target_file="$FUNCMAN_DIR/$name.sh"


# --- This makes sure the name is open ---
            if [ -f "$FUNCMAN_DIR/$name.sh" ] || [ -f "$FUNCMAN_DIR/$name.disabled" ]; then
                echo "Error: '$name' already exists."
                return 1
            fi

# --- This checks if it is already taken ---
            if [ -n "$(type -t "$name" 2>/dev/null)" ]; then
                echo "Error: '$name' is already a system command or alias."
                return 1
            fi

# --- Opens the new file in Xed ---
            xed --new-window --wait "$target_file"

# --- Stops you from leaving empty files behind ---
            if [ ! -s "$target_file" ]; then
                rm -f "$target_file"
                echo "Canceled: file was empty."
                return 1
            fi

# --- Checks if it works and loads it into RAM ---
            if bash -n "$target_file"; then
                source "$target_file"
                echo "Added and loaded '$name'!"
            else
                echo "Syntax error in '$name.sh' — fix it before using."
                return 1
            fi
            ;;

# --- funcman edit -------------------------------------------------------------
        edit)

# --- Verifies a name was given ---
            if [ -z "$name" ]; then
                echo "Error: Remember to put a name."
                return 1
            fi

# --- Sets placeholder variables for file path and state ---
            local target_file=""
            local is_disabled=0

# --- Finds whether the file is enabled or disabled ---
            if [ -f "$FUNCMAN_DIR/$name.sh" ]; then
                target_file="$FUNCMAN_DIR/$name.sh"
            elif [ -f "$FUNCMAN_DIR/$name.disabled" ]; then
                target_file="$FUNCMAN_DIR/$name.disabled"
                is_disabled=1
            else
                echo "Error: '$name' not found."
                return 1
            fi

# --- Opens the file in Xed ---
            xed --new-window --wait "$target_file"

# --- Checks for syntax errors and reloads if enabled ---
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

# --- funcman disable ----------------------------------------------------------
        disable)

# --- makes sure you put a name ---
            if [ -z "$name" ]; then
                echo "Error: Remember to put a name."
                return 1
            fi

# --- Renames .sh to .disabled and removes from RAM ---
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

# --- funcman enable -----------------------------------------------------------
        enable)

# --- Verifies a name was given ---
            if [ -z "$name" ]; then
                echo "Error: Remember to put a name."
                return 1
            fi

# --- Checks for syntax errors, renames to .sh, and loads into RAM ---
            if [ -f "$FUNCMAN_DIR/$name.disabled" ]; then
                # This checks for typos
                if bash -n "$FUNCMAN_DIR/$name.disabled"; then
                    mv "$FUNCMAN_DIR/$name.disabled" "$FUNCMAN_DIR/$name.sh"
                    # This loads it into RAM
                    source "$FUNCMAN_DIR/$name.sh"
                    echo "Enabled and loaded '$name'!"
                else
                    echo "Syntax error in '$name.disabled' — fix it before enabling."
                    return 1
                fi
            else
                echo "Error: Disabled command '$name' not found."
                return 1
            fi
            ;;

# --- funcman rename -----------------------------------------------------------
        rename)

# --- Verifies both old and new names were given ---
            if [ -z "$name" ] || [ -z "$new_name" ]; then
                echo "Error: Usage is 'funcman rename <old_name> <new_name>'."
                return 1
            fi

# --- Verifies the new name has no spaces or invalid characters ---
            if [[ ! "$new_name" =~ ^[a-zA-Z_][a-zA-Z0-9_-]*$ ]]; then
                echo "Error: Invalid name '$new_name' (use only letters, numbers, underscores, or hyphens)."
                return 1
            fi

# --- Verifies the new name is not already taken ---
            if [ -f "$FUNCMAN_DIR/$new_name.sh" ] || [ -f "$FUNCMAN_DIR/$new_name.disabled" ]; then
                echo "Error: '$new_name' already exists."
                return 1
            fi

# --- Renames the file and updates RAM if it is active ---
            if [ -f "$FUNCMAN_DIR/$name.sh" ]; then
                mv "$FUNCMAN_DIR/$name.sh" "$FUNCMAN_DIR/$new_name.sh"


                # Updates RAM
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

# --- funcman delete -----------------------------------------------------------
        delete)

# --- Makes sure you gave it a name ---
            if [ -z "$name" ]; then
                echo "Error: Remember to put a name."
                return 1
            fi

# --- Asks for confirmation, deletes the file, and removes from RAM ---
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

# ==============================================================================
# funcman - Aditional Commands
# ==============================================================================





# --- Unknown Action -----------------------------------------------------------
        *)
            echo "Unknown Action"
            echo "Check funcman help"
            ;;

    # This is the end of the "funcman - Function Manager" section
    esac
}

# ==============================================================================
# funcman - Function Loader
# ==============================================================================

if [ -d "$FUNCMAN_DIR" ]; then

# --- Saves nullglob Settings ---
    _funcman_old_nullglob=$(shopt -p nullglob)
    shopt -s nullglob

# --- Loads all valid Aliases and Functions ---
    for file in "$FUNCMAN_DIR"/*.sh; do
        if bash -n "$file" 2>/dev/null; then
            source "$file"
        else
            echo "Warning: $(basename "$file") has a syntax error and was skipped."
        fi
    done

# --- Loads nullglob Settings ---
    eval "$_funcman_old_nullglob"
    unset _funcman_old_nullglob

fi
