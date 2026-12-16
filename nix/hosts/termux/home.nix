{ pkgs, username, ... }:

{
    # Import the common configurations
    imports = [ ../common-home.nix ];

    # Configurethe user
    home.username = username;
    home.homeDirectory = "/home/${username}";

    # Git identity
    programs.git.settings = {
        user.name = "Voivodic";
        user.email = "rodrigo.voivodic@gmail.com";
    };

    # List of pacckges for this system
    home.packages = with pkgs; [
        # LLM in terminal
        pi-coding-agent
    ];
}
