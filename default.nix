{ lib, stdenv, fetchFromGitHub, nodejs, pnpm, makeWrapper }:

{
  buildPnpmPackage = {
    pname,
    version,
    src,
    pnpmDeps ? null,
    pnpmSha256 ? "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=",
    buildInputs ? [],
    nativeBuildInputs ? [],
    buildScript ? "build",
    installPhase ? null,
    meta ? {},
    ...
  }@args:

  let
    # If pnpmDeps not provided, fetch them using the package-lock
    finalPnpmDeps = if pnpmDeps != null then pnpmDeps else pnpm.fetchDeps {
      inherit pname version src;
      hash = pnpmSha256;
      fetcherVersion = 2;
    };
  in
  stdenv.mkDerivation (lib.recursiveUpdate {
    inherit pname version src;
    
    nativeBuildInputs = [ nodejs pnpm pnpm.configHook makeWrapper ] ++ nativeBuildInputs;
    buildInputs = buildInputs;
    
    pnpmDeps = finalPnpmDeps;
    
    buildPhase = ''
      runHook preBuild
      
      echo "=== DEBUG: Build phase starting ==="
      echo "Current working directory: $(pwd)"
      echo "Contents of current directory:"
      ls -la
      echo "Contents of src directory (if exists):"
      ls -la src/ || echo "No src directory found"
      echo "Environment variables related to pnpm:"
      env | grep -i pnpm || echo "No pnpm env vars"
      echo "pnpmDeps location: $pnpmDeps"
      echo "Contents of pnpmDeps:"
      ls -la $pnpmDeps/ || echo "pnpmDeps not accessible"
      
      # Run the build script
      pnpm run ${buildScript}

      runHook postBuild
    '';
    
    installPhase = if installPhase != null then installPhase else ''
      runHook preInstall
      
      mkdir -p $out
      
      # Use pnpm pack to respect package.json "files" field and .npmignore
      echo "Creating package tarball with pnpm pack..."
      pnpm pack
      
      # Extract the tarball to get only the files that would be published
      TARBALL=$(ls *.tgz | head -n1)
      echo "Extracting $TARBALL..."
      tar -xzf "$TARBALL" --strip-components=1 -C $out/
      
      # Clean up the tarball
      rm "$TARBALL"
      
      runHook postInstall
    '';
    
    meta = lib.recursiveUpdate {
      description = "A package built with pnpm";
      platforms = lib.platforms.all;
    } meta;
    
  } (removeAttrs args [ "pnpmDeps" "pnpmSha256" "buildScript" "meta" "nativeBuildInputs" "buildInputs" ]));
}