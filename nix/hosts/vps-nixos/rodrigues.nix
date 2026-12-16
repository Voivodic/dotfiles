{ pkgs, ... }:

{
    # Import the common configurations
    imports = [ ../common-home.nix ];

    # Configure the user
    home.username = "rodrigues";
    home.homeDirectory = "/home/rodrigues";

    # Git identity for this user
    programs.git.settings = {
        user.name = "nvillanova";
        user.email = "natvnr@gmail.com";
    };

    # List of packages for this user
    home.packages = with pkgs; [
        # LLM in terminal
        antigravity-cli
        opencode
        pi-coding-agent

        # To help AI agents
        rtk
        jq
        agent-browser
        # Headless browser backend for agent-browser
        chromium

        # For managing containers
        podman
        podman-compose
        apptainer
    ];

}
