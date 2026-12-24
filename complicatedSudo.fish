#!/usr/bin/env fish


while read -l line
    set -a code $line
end <input.txt

set variable
set variableData


set linecount 0
for line in $code
    set token (string split ' ' -- "$line")
    set end $token[-1]
    set linecount (math $linecount+1)

    if test "$line[1]" != "#"
        continue

    else if not test -z "$line"
        if not string match -q "*." -- "$end"
            echo "PeriodError on line" $linecount
            exit 1
        end
        
        if test (math $linecount % 5) = 0
            if not string match -q "please*" -- "$line[1]"
                echo "RudenessError on line" $linecount "\"Please not stated\""
                exit 1
            end
        end 
    end
end


set linecount 0
for line in $code
    set token (string split ' ' -- "$line")
    set cmd $token[1]
    set cmd (string lower "$cmd"); or true
    set linecount (math $linecount+1)
    set openingQuotes 2
    set pleaseLine false

    if test (math $linecount % 5) = 0
        set cmd $token[2]
        set openingQuotes 3
        set pleaseLine true
    end
    
    switch $cmd
        case "say"
            if string match -q '"*' -- $token[$openingQuotes]; and string match -q '*".' -- $token[-1]
                set token (string replace -a '"' "" $token)
                set token (string replace -a "." "" $token)
                echo $token[$openingQuotes..-1]

            else
                set i 1
                set token (string replace -a "." "" $token)
                if test $pleaseLine = true
                    set statedVariable  (string replace -a ' ' "" $token[3])
                else 
                    set statedVariable  (string replace -a ' ' "" $token[2])
                end
                

                for word in $variable
                    if test $pleaseLine = true; and contains -- "$statedVariable" $variable[$i]
                        echo $variableData[$i]
                        break
                    else if contains -- "$statedVariable" $variable[$i]
                        echo $variableData[$i]
                        break
                    end
                    set i (math $i+1)
                end
            end
            
            #else
                #echo "SyntaxError on line" $linecount "quotations missing" 
                #exit 1
            #end
        case "ask"

            set token (string replace -a '.' "" $token)

            set closingQuotes
            set intoIndex

            for i in (seq (count $token))
                for q in (string match -r -a '"' -- $token[$i])
                    set -a closingQuotes $i
                end
                if test "$token[$i]" = "into" -a (math (count $closingQuotes) % 2) -eq 0
                    set -a intoIndex $i
                end
                if test (math (count $closingQuotes) % 2) -eq 0; and set -q intoIndex[1]
                    set targetIdx (math $intoIndex[1] + 1)
                    set -g varName $token[$targetIdx]
                end
            end
            

            if test (count $closingQuotes) -gt 2
                echo "SyntaxError on line" $linecount "quotations added" 
                exit 1
            else if test (count $closingQuotes) -lt 2
                echo "SyntaxError on line" $linecount "quotations missing" 
                exit 1
            else if test (count $intoIndex) -gt 1
                echo "SyntaxError on line" $linecount "\"into\" added" 
                exit 1 
            else if not set -q intoIndex[1]
                echo "SyntaxError on line" $linecount "\"into\" missing" 
                exit 1 
            end

            set closingQuotes $closingQuotes[2]

            if string match -q '"*' -- $token[$openingQuotes]; and string match -q '*"' -- $token[$closingQuotes]
                set token (string replace -a '"' "" $token)

                set prompt $token[$openingQuotes..$closingQuotes]

                read -g -P "$prompt" $varName
            end

            set -a variable $varName
            set -a variableData $$varName

            set variable (string replace -a ' ' "" $variable)

            #echo Current variables: $variable
            #echo Data inside variables: $variableData


            #double sign to extract the varible in the varible
            #echo $$varName
    end
end