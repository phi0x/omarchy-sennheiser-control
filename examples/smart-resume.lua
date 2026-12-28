-- Match Hyprland's AVRCP keyboard name, not the audio sink.
local devices = { "hdb-630-(avrcp)" }
local function headsetKey(key, label, method)
  hl.unbind(key)
  o.bind(key, label, { ipc = "media.playPause" },
    { locked = true, device = { inclusive = false, list = devices } })
  o.bind(key, "Smart Resume: " .. label, { ipc = "sennheiserResume." .. method },
    { locked = true, device = { inclusive = true, list = devices } })
end
headsetKey("XF86AudioPause", "Pause", "pause")
headsetKey("XF86AudioPlay", "Play", "play")
