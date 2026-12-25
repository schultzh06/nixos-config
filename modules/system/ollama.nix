{
    flake.modules.nixos.ollama = { pkgs, ... }: {
        services.ollama = {
            enable = true;
            package = pkgs.ollama-rocm;
            environmentVariables = {
                OLLAMA_CONTEXT_LENGTH = "32768";
                OLLAMA_FLASH_ATTENTION = "1";
                OLLAMA_KV_CACHE_TYPE = "q8_0";
            };
        };
    };

    flake.modules.homeManager.ollama = { pkgs, ... }: {
        home.packages = [
            pkgs.oterm
            pkgs.stable-diffusion-cpp-vulkan
        ];
    };
}
