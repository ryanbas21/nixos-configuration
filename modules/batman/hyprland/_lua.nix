# Helpers for home-manager's Lua renderer (manual import).
{ lib }:
rec {
  # --- Lua config helpers (configType = "lua"): home-manager's
  # Lua renderer emits hl.<key>(...) per settings key, and raw Lua
  # enters it through mkLuaInline — the hl.dsp.* dispatchers are
  # runtime objects, not serializable values. _args turns an
  # attrset into a multi-argument call (hl.bind's
  # key/dispatcher/flags triple).
  raw = lib.generators.mkLuaInline;
  dsp = s: raw "hl.dsp.${s}";
  bind = key: action: {
    _args = [
      key
      action
    ];
  };
  bindOpts = key: action: opts: {
    _args = [
      key
      action
      opts
    ];
  };
}
