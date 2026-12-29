function __load-em --description="Loads Fish shell function descriptions."
    # https://github.com/fish-shell/fish-shell/issues/1915#issuecomment-72315918

    for i in (functions | tr , ' ')
        functions $i >/dev/null
    end
end
