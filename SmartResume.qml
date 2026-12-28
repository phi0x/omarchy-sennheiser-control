import QtQuick
import Quickshell.Services.Mpris
import qs.Commons

Item {
  id: root

  ResumeGuard {
    id: guard
    players: Mpris.players.values.filter(p => p && !String(p.dbusName).includes("playerctld"))
    pausedState: MprisPlaybackState.Paused
    stoppedState: MprisPlaybackState.Stopped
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
