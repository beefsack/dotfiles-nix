{
  config,
  lib,
  pkgs,
  ...
}:

let
  agentsMd = ../../home/.agents/AGENTS.md;
  jsonFormat = pkgs.formats.json { };
  yamlFormat = pkgs.formats.yaml { };

  ompConfig = yamlFormat.generate "omp-config.yml" {
    startup.quiet = true;
    skills.customDirectories = [ "${config.home.homeDirectory}/.agents/skills" ];
    theme.dark = "dark-dracula";
    symbolPreset = "unicode";
    composer.shape = "rail";
    statusLine.compactThinkingLevel = false;
    spelling.autocomplete = "off";
    setupVersion = 3;
    modelRoles.default = "claude-bridge/claude-opus-5-5:high";
    completion.notify = "off";
    dev.autoqaConsent = "denied";
    task.maxConcurrency = 3;
    task.maxRecursionDepth = 3;
    compaction = {
      experimentalContextManagement = true;
      thresholdTokens = 200000;
    };
  };
in
{
  home.file."AGENTS.md".source = agentsMd;
  # omp reads user context from ~/.agents/AGENTS.md, not ~/AGENTS.md
  home.file.".agents/AGENTS.md".source = agentsMd;
  home.file.".agents/skills" = {
    source = ../../home/.agents/skills;
    recursive = true;
  };
  home.file.".gemini/config/skills.json".source = jsonFormat.generate "skills.json" {
    entries = [
      { path = "${config.home.homeDirectory}/.agents/skills"; }
    ];
  };
  home.file.".omp/agent/agents" = {
    source = ../../home/.omp/agent/agents;
    recursive = true;
  };

  # omp expects a writable config.yml rather than a read-only store symlink
  home.activation.ompConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/.omp/agent"
    run install -m 600 ${ompConfig} "$HOME/.omp/agent/config.yml"
  '';

  home.packages = with pkgs; [
    herdr
    lmstudio
    omp
  ];

  programs.antigravity-cli = {
    enable = true;
    context.GEMINI = agentsMd;
  };

  programs.claude-code = {
    enable = true;
    rules."AGENTS.md" = agentsMd;
  };

  programs.codex = {
    enable = true;
    context = agentsMd;
  };

  programs.crush = {
    enable = true;
    settings.options.context_paths = [ "~/AGENTS.md" ];
  };

  programs.opencode = {
    enable = true;
    context = agentsMd;
    cli = {
      theme.name = "dracula";
      keybinds = {
        "session.first" = "ctrl+g";
        "session.last" = "ctrl+alt+g";
        "input.line.home" = "ctrl+a,home";
        "input.line.end" = "ctrl+e,end";
        "input.buffer.home" = "ctrl+shift+a";
        "input.buffer.end" = "ctrl+shift+e";
      };
    };
    settings = {
      default_agent = "orchestrator";
      providers = {
        google.models.gemini-4-hydrogen.body.service_tier = "flex";
        openrouter.models."google/gemini-4-hydrogen".body.service_tier = "flex";
        commandcode.models."meta/muse-ember" = {
          name = "Muse Ember 1.0";
          limit = {
            context = 1048576;
            output = 131072;
          };
          capabilities = {
            tools = true;
            input = [
              "text"
              "image"
            ];
            output = [ "text" ];
            reasoning = {
              supported = true;
              effort = [
                "low"
                "medium"
                "high"
                "xhigh"
                "max"
              ];
            };
          };
          settings.reasoningEffort = "max";
        };
      };
      plugins = [
        "@openchamber/opencode-claude"
        "github:beefsack/auto-context-handover"
      ];
      skills.urls = [
        "https://raw.githubusercontent.com/beefsack/processed-beef/main/skills/"
      ];
      experimental.subagent_depth = 3;
      agents = {
        orchestrator = {
          model = "claude-code/claude-opus-5-5#high";
          mode = "primary";
          permissions = [
            {
              action = "subagent";
              resource = "*";
              effect = "allow";
            }
          ];
          system = "Load the processed-beef skill. Use the lead agent for the lead role. Use the worker agent for the worker role.";
        };
        lead = {
          model = "openai/gpt-6.2-sol#medium";
          mode = "subagent";
          permissions = [
            {
              action = "subagent";
              resource = "*";
              effect = "deny";
            }
            {
              action = "subagent";
              resource = "worker";
              effect = "allow";
            }
            {
              action = "subagent";
              resource = "explore";
              effect = "allow";
            }
            {
              action = "subagent";
              resource = "scout";
              effect = "allow";
            }
          ];
        };
        worker = {
          model = "opencode-go/muse-spark-1.3-contributor#high";
          mode = "subagent";
          permissions = [
            {
              action = "subagent";
              resource = "*";
              effect = "deny";
            }
            {
              action = "subagent";
              resource = "explore";
              effect = "allow";
            }
            {
              action = "subagent";
              resource = "scout";
              effect = "allow";
            }
          ];
        };
        explore.model = "opencode-go/muse-spark-1.3-contributor#high";
        general.model = "opencode-go/muse-spark-1.3-contributor#high";
        scout.model = "opencode-go/muse-spark-1.3-contributor#high";
      };
    };
  };
}
