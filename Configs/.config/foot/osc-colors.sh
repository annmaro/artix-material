if [ -r "$HOME/.config/foot/osc-colors.env" ]; then
  . "$HOME/.config/foot/osc-colors.env"
  printf '\033]10;%s\033\\\033]11;[92]%s\033\\\033]12;%s\033\\\033]17;%s\033\\\033]19;%s\033\\\033]4;0;%s\033\\\033]4;1;%s\033\\\033]4;2;%s\033\\\033]4;3;%s\033\\\033]4;4;%s\033\\\033]4;5;%s\033\\\033]4;6;%s\033\\\033]4;7;%s\033\\\033]4;8;%s\033\\\033]4;9;%s\033\\\033]4;10;%s\033\\\033]4;11;%s\033\\\033]4;12;%s\033\\\033]4;13;%s\033\\\033]4;14;%s\033\\\033]4;15;%s\033\\' \
    "$FOOT_FG" "$FOOT_BG" "$FOOT_CURSOR" "$FOOT_SEL_BG" "$FOOT_SEL_FG" \
    "$FOOT_C0" "$FOOT_C1" "$FOOT_C2" "$FOOT_C3" "$FOOT_C4" "$FOOT_C5" "$FOOT_C6" "$FOOT_C7" \
    "$FOOT_C8" "$FOOT_C9" "$FOOT_C10" "$FOOT_C11" "$FOOT_C12" "$FOOT_C13" "$FOOT_C14" "$FOOT_C15"
fi
