macro label name {
    label name
    if ~ used name
        display `name # " is defined but not used.",13,10
    end if
}

