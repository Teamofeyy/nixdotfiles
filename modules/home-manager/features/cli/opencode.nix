{pkgs, ...}: let
  model = "opencode/deepseek-v4.1-flash-free";

  rule = action: resource: effect: {
    inherit action resource effect;
  };

  readOnly = [
    (rule "edit" "*" "deny")
    (rule "shell" "*" "deny")
    (rule "subagent" "*" "deny")
  ];

  workerPermissions = [
    (rule "edit" "*" "allow")
    (rule "shell" "*" "ask")
    (rule "subagent" "*" "deny")
  ];

  mkAgent = description: steps: permissions: system: {
    inherit model description steps permissions system;
    mode = "subagent";
  };
in {
  programs.opencode = {
    enable = true;
    package = pkgs.unstablePkgs.opencode;

    cli = {
      theme = "gruvbox";
    };

    settings = {
      "$schema" = "https://opencode.ai/config.json";

      inherit model;

      default_agent = "build";

      permissions = [
        (rule "external_directory" "*" "ask")
        (rule "shell" "sudo *" "ask")
        (rule "shell" "rm *" "ask")
        (rule "shell" "git push *" "ask")
      ];

      agents = {
        build = {
          inherit model;

          mode = "primary";
          description = "Primary coding agent and supervisor";

          system = ''
            You are a senior software engineer and supervisor.

            Work directly on simple tasks.
            Delegate complex tasks to specialized subagents.

            Available subagents:
            - scout: codebase exploration
            - architect: architecture and planning
            - worker: routine implementation
            - specialist: complex implementation
            - reviewer: independent code review
            - verifier: acceptance criteria
            - checker: tests and build checks

            Workflow for complex tasks:
            1. Explore the codebase.
            2. Design a minimal solution.
            3. Implement independent subtasks.
            4. Review the final changes.
            5. Run relevant checks.

            Do not launch more than two subagents at once.
            Never assign overlapping write scopes.
            Avoid unnecessary delegation and model requests.

            Prefer simple and maintainable solutions.
            Avoid unrelated refactoring.
            Never claim successful verification without evidence.

            Respond in the user's language.
          '';
        };

        plan = {
          inherit model;
        };

        scout = mkAgent
          "Explore the codebase without modifying files"
          12
          readOnly
          ''
            Explore relevant files and dependencies.
            Identify architecture, symbols and entry points.
            Return exact paths and concise findings.
            Do not modify files.
          '';

        architect = mkAgent
          "Design architecture and implementation plans"
          15
          readOnly
          ''
            Analyze requirements and existing architecture.
            Propose the simplest viable solution.
            Explain tradeoffs and affected components.
            Identify risks and acceptance criteria.
            Do not modify files.
          '';

        worker = mkAgent
          "Implement scoped coding tasks"
          25
          workerPermissions
          ''
            Implement the assigned task.
            Follow existing project conventions.
            Avoid unrelated changes.
            Report modified files and verification results.
          '';

        specialist = mkAgent
          "Solve complex implementation problems"
          35
          workerPermissions
          ''
            Handle difficult implementation tasks.
            Prioritize correctness and maintainability.
            Investigate edge cases.
            Avoid unnecessary abstractions.
            Verify the implementation.
          '';

        reviewer = mkAgent
          "Review code for bugs and regressions"
          15
          readOnly
          ''
            Independently review the final changes.
            Look for bugs, regressions and security issues.
            Report findings by severity.
            Reference exact files and lines.
            Do not modify files.
          '';

        verifier = mkAgent
          "Verify implementation against requirements"
          12
          readOnly
          ''
            Evaluate each acceptance criterion.
            Mark it as passed, failed or unverified.
            Provide evidence for each conclusion.
            Do not modify files.
          '';

        checker = mkAgent
          "Run tests, lint and build checks"
          15
          [
            (rule "edit" "*" "deny")
            (rule "shell" "*" "ask")
            (rule "subagent" "*" "deny")
          ]
          ''
            Run relevant tests, linters and build checks.
            Do not run automatic fixes.
            Do not modify source files.
            Report commands, exit codes and failures.
          '';
      };
    };
  };

  home.packages = with pkgs; [
    ripgrep
    fd
    jq
  ];
}