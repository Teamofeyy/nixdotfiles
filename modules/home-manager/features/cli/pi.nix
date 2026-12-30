{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  agentDir = "${config.home.homeDirectory}/.pi/agent";
  proxy = "http://localhost:2080";

  provider = "netcraze";
  model = "vi";
  agentModel = "${provider}/${model}";

  greatRussian = pkgs.fetchFromGitHub {
    owner = "frolin";
    repo = "great-russian-skill";
    rev = "c9ba8661768927c21b7ba5608e63dce832c568b5";
    hash = "sha256-w1XtzXXxj5x/7JEEtPbnpAjMpRCID6sKTZjxDo96kUI=";
  };

  humanizerRu = pkgs.fetchFromGitHub {
    owner = "ilyautov";
    repo = "humanizer-ru";
    rev = "8441bb18b185041df7c79d28384b78809d3727fe";
    hash = "sha256-V28kBJXny4wE3LF9pOt5rcChCjOPyO+4nUyfL9oOaLs=";
  };

  humanizer = pkgs.fetchFromGitHub {
    owner = "blader";
    repo = "humanizer";
    rev = "a32f24407364c74c812b43c15926d638bee1e072";
    hash = "sha256-QlDk018RSGwHeLbPGQXSvtFpQTSsD+3pEVdaigTb3zQ=";
  };

  rustSkills = pkgs.fetchFromGitHub {
    owner = "leonardomso";
    repo = "rust-skills";
    rev = "fd2a861ab0406a4ac536a55274d14ea6fd1ca9c9";
    hash = "sha256-B6E8JP78/wDdJYHp1l5cpEgxRuCzAhOhUtst4pueMw0=";
  };

  agentBrowser = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "agent-browser-bin";
    version = "0.45.0";

    src = pkgs.fetchurl {
      url = "https://github.com/vercel-labs/agent-browser/releases/download/v${version}/agent-browser-linux-x64";
      hash = "sha256-Xv8rqquzN+xyjkVxzPsiitH7a6vOUp/K96YGL83sYIc=";
    };

    nativeBuildInputs = [pkgs.autoPatchelfHook];

    dontUnpack = true;
    dontStrip = true;

    installPhase = ''
      runHook preInstall
      install -Dm755 "$src" "$out/bin/agent-browser"
      runHook postInstall
    '';
  };

  readTools = [
    "read"
    "grep"
    "find"
    "ls"
    "contact_supervisor"
  ];

  writeTools =
    readTools
    ++ [
      "bash"
      "edit"
      "write"
    ];

  roles = {
    scout = {
      description = "Explore codebase and collect evidence";
      tools = readTools;
      writer = false;
      prompt = ''
        Explore the relevant codebase.
        Return exact file paths, symbols and findings.
        Do not modify files.
        Keep the report concise.
      '';
    };

    worker = {
      description = "Implement scoped coding tasks";
      tools = writeTools;
      writer = true;
      prompt = ''
        Implement the assigned task.
        Follow existing project conventions.
        Avoid unrelated refactoring.
        Report changed files and verification results.
      '';
    };

    specialist = {
      description = "Handle difficult implementation tasks";
      tools = writeTools;
      writer = true;
      prompt = ''
        Solve complex implementation problems.
        Prioritize correctness, security and maintainability.
        Inspect edge cases before modifying code.
        Verify the implementation.
      '';
    };

    architect = {
      description = "Analyze architecture and design solutions";
      tools = readTools;
      writer = false;
      prompt = ''
        Analyze architecture and propose a solution.
        Explain tradeoffs and affected components.
        Prefer the simplest viable design.
        Do not modify files.
      '';
    };

    reviewer = {
      description = "Independently review code changes";
      tools = readTools;
      writer = false;
      prompt = ''
        Review the final implementation.
        Find bugs, regressions and security issues.
        Reference exact files and lines.
        Do not modify files.
      '';
    };

    verifier = {
      description = "Verify original acceptance criteria";
      tools = readTools;
      writer = false;
      prompt = ''
        Evaluate every acceptance criterion independently.
        Mark each as passed, failed or unverified.
        Provide evidence for each conclusion.
        Do not modify files.
      '';
    };

    checker = {
      description = "Run tests, lint and build checks";
      tools = readTools ++ ["bash"];
      writer = false;
      prompt = ''
        Run relevant tests and build checks.
        Do not run automatic fixes.
        Report commands, exit codes and failures.
        Do not modify source files.
      '';
    };
  };

  agentFiles =
    lib.mapAttrs' (
      name: role:
        lib.nameValuePair ".pi/agent/agents/${name}.md" {
          text = ''
            ---
            name: ${name}
            description: ${role.description}
            model: ${agentModel}
            thinking: high
            tools: ${builtins.concatStringsSep ", " role.tools}
            systemPromptMode: append
            inheritProjectContext: true
            inheritGlobalContext: false
            inheritSkills: true
            defaultContext: fresh
            async: true
            advertise: true
            allowNestedSubagents: false
            acceptanceRole: ${
              if role.writer
              then "writer"
              else "read-only"
            }
            ---

            Follow the supervisor's assigned scope.
            Do not delegate to additional subagents.
            Avoid unnecessary model and tool calls.
            Report blockers instead of guessing.

            ${role.prompt}
          '';
        }
    )
    roles;
in {
  imports = [
    inputs.pi.homeModules.default
    inputs.hunk.homeManagerModules.default
  ];

  config = {
    programs.hunk = {
      enable = true;

      settings = {
        mode = "split";
        line_numbers = true;
      };
    };

    programs.pi.coding-agent = {
      enable = true;

      settings = {
        defaultProvider = provider;
        defaultModel = model;
        defaultThinkingLevel = "high";

        defaultProjectTrust = "ask";

        enableInstallTelemetry = false;
        enableAnalytics = false;

        quietStartup = false;
        theme = "system";

        extensions = [
          "+builtin:mcp"
        ];

        packages = [
          "npm:pi-web-access@0.49.0"
          "npm:pi-agent-browser-native@0.9.92"
          "npm:@juicesharp/rpiv-todo@2.16.0"
          "npm:@juicesharp/rpiv-ask-user-question@2.16.0"
          "npm:billion-context@0.1.219"
          "git:github.com/monadix/pi-universal-usage@52aed97d5c6c406aa45e09bbe235b866f8848677"
          "npm:@narumitw/pi-btw@0.68.1"
          "npm:pi-subagents@0.91.0"
          "npm:@plannotator/pi-extension@0.29.51"
          "npm:@dietrichgebert/ponytail@5.4.0"
          "npm:pi-cliproxyapi-provider@0.17.0"
          "npm:rea-agents@7.2.0"
          "npm:modern-web-guidance@1.0.5"
        ];

        compaction = {
          enabled = true;
          reserveTokens = 16384;
          keepRecentTokens = 20000;
        };

        retry = {
          enabled = true;
          maxRetries = 3;
          baseDelayMs = 3000;
          maxAgentDelayMs = 30000;

          provider = {
            timeoutMs = 3600000;
            maxRetries = 0;
            maxRetryDelayMs = 60000;
          };
        };
      };

      skills = [
        greatRussian
        "${humanizerRu}/skills/humanizer-ru"
        humanizer
        rustSkills
      ];

      environment = {
        PI_CODING_AGENT_DIR.value = agentDir;
        PI_SKIP_VERSION_CHECK.value = "1";
        PI_TELEMETRY.value = "0";

        PLANNOTATOR_BROWSER.value = "${pkgs.xdg-utils}/bin/xdg-open";

        AGENT_BROWSER_EXECUTABLE_PATH.value = "${pkgs.chromium}/bin/chromium";

        JAVA_HOME.value = "${pkgs.jdk21}/lib/openjdk";

        REA_JADX_MCP_JAR.value = "${config.home.homeDirectory}/.local/share/rea/android/jadx-headless-mcp-0.7.1-all.jar";

        NODE_USE_ENV_PROXY.value = "1";

        NO_PROXY.value = "localhost,127.0.0.1,::1,172.16.20.91";
      };
    };

    home.file =
      agentFiles
      // {
        ".pi/agent/models.json".text = builtins.toJSON {
          providers.${provider} = {
            baseUrl = "https://vi.sr480.netcraze.pro/v1";
            api = "openai-completions";
            apiKey = "$VI_API_KEY";
            models = [
              {
                id = model;
                name = "Vi";
                reasoning = true;
                contextWindow = 524288;
              }
            ];
          };
        };

        ".pi/agent/extensions/herdr-agent-state.ts".source = "${inputs.herdr}/src/integration/assets/pi/herdr-agent-state.ts";

        ".pi/agent/extensions/subagent/config.json".text = builtins.toJSON {
          maxActiveAsyncRunsPerSession = 2;
          timeoutMs = 3600000;
        };

        ".pi/agent/plannotator.json".text = builtins.toJSON {
          executionMode = "external";
        };

        ".pi/agent/mcp.json".text = builtins.toJSON {
          mcpServers.rea = {
            command = "${pkgs.nodejs_24}/bin/node";

            args = [
              "${agentDir}/npm/node_modules/rea-agents/scripts/rea.mjs"
              "mcp"
            ];

            exposure = "deferred";
            description = "Local reverse engineering";
          };
        };

        ".pi/agent/APPEND_SYSTEM.md".text = ''
          You are the primary coding agent and supervisor.

          Use subagents selectively:

          - scout: codebase exploration
          - architect: architecture and planning
          - worker: routine implementation
          - specialist: complex implementation
          - reviewer: independent code review
          - verifier: acceptance criteria
          - checker: tests and build checks

          For simple tasks, work directly.
          For complex tasks, delegate bounded subtasks.

          Run no more than two subagents concurrently.
          Never assign overlapping write scopes.
          Do not delegate recursively.

          Prefer concise responses.
          Use complete prose for documentation.
          Never claim verification without evidence.
        '';
      };

    xdg.configFile."billion-context/billion-context.json".text = builtins.toJSON {
      host = "127.0.0.1";

      autoUpdate = false;
      advisoryCheck = false;

      pi.subagents = false;
      pi.inline = false;

      proxy = "";
      upstreamProxyMode = "direct";

      providers."http://172.16.20.91:8317".proxy = "";
      providers."https://api.deepseek.com".proxy = "";
      providers."https://opencode.ai".proxy = "";

      providers."https://api.openai.com".proxy = proxy;
      providers."https://chatgpt.com".proxy = proxy;
    };

    home.packages = with pkgs; [
      nodejs_24
      jdk21

      (python3.withPackages (ps: [
        ps.razdel
        ps.pymorphy3
      ]))

      gnumake
      stdenv.cc

      git
      gh
      glab

      ripgrep
      fd
      jq

      curl
      wget

      patch
      diffutils

      ffmpeg
      yt-dlp

      chromium
      agentBrowser
    ];
  };
}
