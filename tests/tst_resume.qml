import QtQuick
import QtTest
import ".."

TestCase {
  name: "SmartResume"

  component Player: QtObject {
    property int playbackState: 1
    readonly property bool isPlaying: playbackState === 1
    property bool canPause: true
    property bool canPlay: true
    property string trackTitle: "First"
    property string trackArtist: "Artist"
    property var metadata: ({})
    signal trackChanged()
    function play() { playbackState = 1 }
    function pause() { playbackState = 2 }
  }
  Player { id: a }
  Player { id: b }
  ResumeGuard { id: guard; players: []; pausedState: 2; stoppedState: 0 }

  function init() {
    guard.clear()
    guard.players = [a, b]
    a.trackTitle = "First"
    a.canPause = true
    a.play()
    b.pause()
  }

  function test_resumeOnce() {
    guard.pause()
    verify(!a.isPlaying)
    guard.pause()
    guard.resume()
    verify(a.isPlaying)
    a.pause()
    guard.resume()
    verify(!a.isPlaying)
  }
  function test_alreadyPaused() {
    a.pause()
    guard.pause()
    guard.resume()
    verify(!a.isPlaying && !b.isPlaying)
  }
  function test_changedTrack() {
    guard.pause()
    a.trackTitle = "Next"
    guard.resume()
    verify(!a.isPlaying)
  }
  function test_removedPlayer() {
    guard.pause()
    guard.players = [b]
    guard.resume()
    verify(!a.isPlaying && !b.isPlaying)
  }
  function test_otherPlayer() {
    guard.pause()
    b.play()
    guard.resume()
    verify(!a.isPlaying && b.isPlaying)
  }
  function test_manualRestart() {
    guard.pause()
    a.play()
    a.pause()
    guard.resume()
    verify(!a.isPlaying)
  }
  function test_ambiguous() {
    b.play()
    guard.pause()
    verify(a.isPlaying && b.isPlaying)
  }
  function test_stopped() {
    guard.pause()
    a.playbackState = 0
    guard.resume()
    verify(!a.isPlaying)
  }
  function test_unavailable() {
    a.canPause = false
    guard.pause()
    verify(!guard.pending)
    guard.players = []
    compare(guard.pause(), "ignored")
  }
}
