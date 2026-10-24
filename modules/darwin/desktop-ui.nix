{ ... }:
{
  # Dock: on the left, hidden until hovered
  system.defaults.dock = {
    orientation = "left";
    autohide = true;
    mru-spaces = false;
  };

  # Spaces: "Displays have separate Spaces"
  system.defaults.spaces.spans-displays = false;
}
