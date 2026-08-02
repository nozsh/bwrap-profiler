# Starsector: composed from .core bricks + run/dir
# -r/-d on CLI still override @run/@dir below if given

# i wanna play with gpu acceleration
@include gpu
# i wanna play with sound
@include audio
# starsector is does not natively support wayland
@include x11

# starsector system config dir
@allow ~/.java/.userPrefs/com/fs/starfarer
# scenario: "mods" is symlink in game root (...Starsector/mods <-- symlink)
@allow ~/Game Mods/Starsector/mods
# starsector root dir
@dir ~/Games/Starsector
# starsector run command
@run ./starsector.sh
