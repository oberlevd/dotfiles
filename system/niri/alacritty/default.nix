_:

{
  programs.alacritty = {
    enable = true;

    settings = {
      font = {
        normal.family = "JetBrainsMono Nerd Font Mono";
        size = 12;
      };

      window.padding = {
        x = 10;
        y = 10;
      };

      scrolling.history = 10000;
    };
  };
}
