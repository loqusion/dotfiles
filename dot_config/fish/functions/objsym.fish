function objsym --description 'Filter objdump output to the disassembly of one symbol'
    if test (count $argv) -ne 1
        echo "usage: objdump -d FILE | objsym SYMBOL" >&2
        return 2
    end

    # Escape BRE metacharacters and the / delimiter so the symbol matches literally
    set -l sym (string replace -ra '[][\\\\.*^$/]' '\\\\$0' -- $argv[1])

    sed -n "/<$sym>:/,/^\$/p"
end
