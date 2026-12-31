import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.Commons

Item {
  id: root

  ResumeGuard {
    id: guard
    players: Mpris.players.values.filter(p => p && !String(p.dbusName).includes("playerctld"))
    pausedState: MprisPlaybackState.Paused
    stoppedState: MprisPlaybackState.Stopped

    // Match Omarchy's media OSD without toggling the active player again.
    onPlaybackRequested: (action, player) => {
      const label = player.trackTitle || player.identity || player.desktopEntry
      const message = label && player.trackArtist ? label + " - " + player.trackArtist
                      : label || I18n.t("media." + action)
      Quickshell.execDetached(["omarchy-shell", "-q", "osd", "show",
                               JSON.stringify({icon: "media-" + action, message: message})])
    }
  }

  ShellIpc {
    target: "sennheiserResume"
    function pause(): string { return guard.pause() }
    function play(): string { return guard.resume() }
    function status(): string {
      return guard.pending ? "armed" : "idle"
    }
  }
}
