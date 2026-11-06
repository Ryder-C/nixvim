{
  config,
  lib,
  ...
}: let
  jjMap = mode: key: lua: desc: {
    inherit mode key;
    action.__raw = "function() ${lua} end";
    options = {
      silent = true;
      inherit desc;
    };
  };
in {
  plugins = {
    # History-aware diff backend for jj.nvim (also handles <S-h> range history from the log buffer)
    diffview.enable = true;

    # Used as jj's diff editor for `jj split` / `jj squash -i` / `jj diffedit`. Point jj at it with:
    #   [ui]
    #   diff-editor = ["nvim", "-c", "DiffEditor $left $right $output"]
    hunk.enable = true;

    jj = {
      enable = true;
      settings = {
        picker.snacks = {};
        diff.backend = "diffview";
        editor = {
          auto_insert = true;
          window = {
            type = "floating";
            floating_width = 0.8;
            floating_height = 0.7;
          };
        };
        terminal.window.type = "floating";
        cmd = {
          describe.editor.keymaps.close = ["q" "<C-c>"];
          log.close_on_edit = false;
          # The plugin defaults to Meld/Mergiraf; use jj's configured merge tool in a float instead
          resolve_strategies = [
            {
              name = "jj resolve";
              args = [];
              external = false;
            }
          ];
        };
      };
    };
  };

  keymaps = lib.mkIf config.plugins.jj.enable [
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>j";
      action = "+jj";
      options = {
        desc = "+jj";
      };
    }

    # Views
    (jjMap "n" "<leader>jl" "require('jj.cmd').log({})" "Log")
    (jjMap "n" "<leader>jL" "require('jj.cmd').log({ revisions = 'all()' })" "Log (all)")
    (jjMap "n" "<leader>js" "require('jj.cmd').status()" "Status")
    (jjMap "n" "<leader>jj" "require('jj.picker').status()" "Changed files")
    (jjMap "n" "<leader>jh" "require('jj.picker').file_history()" "File history")
    (jjMap "n" "<leader>jd" "require('jj.diff').open_vdiff()" "Diff buffer vs @-")
    (jjMap "n" "<leader>jD" "require('jj.cmd').diff()" "Diff @")
    (jjMap "n" "<leader>ja" "require('jj.annotate').line()" "Annotate line")
    (jjMap "n" "<leader>jA" "require('jj.annotate').file()" "Annotate file")

    # Changes
    (jjMap "n" "<leader>jm" "require('jj.cmd').describe()" "Describe (message)")
    (jjMap "n" "<leader>jc" "require('jj.cmd').commit()" "Commit")
    (jjMap "n" "<leader>jn" "require('jj.cmd').new({ show_log = true })" "New")
    (jjMap "n" "<leader>jN" "require('jj.cmd').new({ show_log = true, with_input = true })" "New on…")
    (jjMap "n" "<leader>je" "require('jj.cmd').edit()" "Edit")
    (jjMap "n" "<leader>jS" "require('jj.cmd').squash()" "Squash into parent")
    (jjMap "n" "<leader>jx" "require('jj.cmd').split()" "Split")
    (jjMap "n" "<leader>jr" "require('jj.cmd').rebase()" "Rebase")
    (jjMap "n" "<leader>jX" "require('jj.cmd').abandon()" "Abandon")
    (jjMap "n" "<leader>ju" "require('jj.cmd').undo()" "Undo")
    (jjMap "n" "<leader>jU" "require('jj.cmd').redo()" "Redo")

    # Conflicts
    (jjMap "n" "<leader>jC" "require('jj.picker').conflict()" "Conflicted revisions")
    (jjMap "n" "<leader>jk" "require('jj.picker').conflict_sections()" "Conflict sections")

    # Remote
    (jjMap "n" "<leader>jf" "require('jj.cmd').fetch()" "Fetch")
    (jjMap "n" "<leader>jp" "require('jj.cmd').push()" "Push")
    (jjMap "n" "<leader>jo" "require('jj.cmd').open_pr()" "Open PR")
    (jjMap "n" "<leader>jO" "require('jj.cmd').open_pr({ list_bookmarks = true })" "Open PR (pick bookmark)")
    {
      mode = "n";
      key = "<leader>jw";
      action = "<cmd>Jbrowse<CR>";
      options = {
        silent = true;
        desc = "Browse on remote";
      };
    }
    {
      mode = "v";
      key = "<leader>jw";
      action = ":Jbrowse<CR>";
      options = {
        silent = true;
        desc = "Browse on remote";
      };
    }

    # Bookmarks
    {
      mode = "n";
      key = "<leader>jb";
      action = "+bookmark";
      options = {
        desc = "+bookmark";
      };
    }
    (jjMap "n" "<leader>jbc" "require('jj.cmd').bookmark_create()" "Create")
    (jjMap "n" "<leader>jbm" "require('jj.cmd').bookmark_move()" "Move")
    (jjMap "n" "<leader>jbd" "require('jj.cmd').bookmark_delete()" "Delete")
    (jjMap "n" "<leader>jbt" "require('jj.cmd').bookmark_track()" "Track")
    (jjMap "n" "<leader>jbf" "require('jj.cmd').bookmark_forget()" "Forget")
  ];
}
