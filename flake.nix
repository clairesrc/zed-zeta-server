{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };
  outputs = { self, nixpkgs }: 
    let 
      pkgs = import nixpkgs {
        system = "x86_64-linux";
      };
      # pythonEnv = pkgs.python3.withPackages (x: with python; []);
      zedZetaServer = pkgs.python313Packages.buildPythonApplication {
        name = "zed-zeta-server";
        version = "0.1.0";

        src = ./.;

        buildInputs = with pkgs.python313Packages; [
          fastapi
          httpx
          rich
          uvicorn
          ipykernel
        ];

        phases = [ "buildPhase" "installPhase" ];

        buildPhase = ''
          mkdir $out
          cp -r $src $out
        '';

        installPhase = ''
          mkdir -p $out/bin
          cp -r $src/run.sh $out/bin/zed-zeta-server
          chmod +x $out/bin/zed-zeta-server
          '';

        # pythonImportsCheck = [ "sync.server" ];

        # meta = with nixpkgs.lib; {
        #   description = "Zed Zeta Server for Ollama and VLLM";
        # };
      };
    in {
      packages.x86_64-linux.default = zedZetaServer;
    };
}