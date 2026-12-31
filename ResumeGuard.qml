import QtQuick

Item {
  id: root
  required property var players
  required property int pausedState
  required property int stoppedState
  property var pending: null
  property string track: ""

  signal playbackRequested(string action, var player)

  function fingerprint(player) {
    const metadata = player.metadata || {}
    return JSON.stringify([metadata["mpris:trackid"], metadata["xesam:url"],
                           player.trackTitle, player.trackArtist])
  }

  function clear() {
    pending = null
    track = ""
    expiry.stop()
  }

  function pause() {
    if (pending) return "already armed"
    const playing = players.filter(p => p && p.isPlaying)
    const player = playing.length === 1 ? playing[0] : null
    if (!player || !player.isPlaying || !player.canPause) return "ignored"
    track = fingerprint(player)
    pending = player
    expiry.restart()
    player.pause()
    playbackRequested("pause", player)
    return "pause requested"
  }

  function resume() {
    const player = pending
    const expected = track
    clear()
    if (!player || players.indexOf(player) < 0 || !player.canPlay ||
        player.playbackState !== pausedState || fingerprint(player) !== expected ||
        players.some(p => p && p.isPlaying)) return "ignored"
    player.play()
    playbackRequested("play", player)
    return "play requested"
  }

  // Never keep permission to resume across a track change or manual restart.
  Connections {
    target: root.pending
    function onPlaybackStateChanged() {
      const p = root.pending
      if (p && (p.isPlaying || p.playbackState === root.stoppedState)) root.clear()
    }
    function onTrackChanged() { root.clear() }
  }
  onPlayersChanged: if (pending && players.indexOf(pending) < 0) clear()
  Timer { id: expiry; interval: 300000; onTriggered: root.clear() }
}
