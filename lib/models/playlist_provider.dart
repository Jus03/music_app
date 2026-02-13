import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:music_app/models/song.dart';

class PlaylistProvider extends ChangeNotifier {
  final List<Song> _playlist = [
    Song(
      songName: "love",
      artistName: "wave to earth",
      albumArtImagePath: "assets/images/love.jpg",
      audioPath: "assets/audio/love.mp3",
    ),
    Song(
      songName: "seasons",
      artistName: "wave to earth",
      albumArtImagePath: "assets/images/w2e.png",
      audioPath: "assets/audio/seasons.mp3",
    ),
    Song(
      songName: 'Apocalypse',
      artistName: 'Cigarettes After Sex',
      albumArtImagePath: 'assets/images/cas.jpg',
      audioPath: 'assets/audio/apocalypse.mp3',
    ),
  ];

  int? _currentSongIndex = 0;

  // Use just_audio instead of audioplayers
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Duration
  Duration _currentDuration = Duration.zero;
  Duration _totalDuration = Duration.zero;

  // Playing bool
  bool _isPlaying = false;

  // Constructor
  PlaylistProvider() {
    _initAudioSession();
    listenToDuration();
  }

  // Initialize audio session for background playback
  Future<void> _initAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    
    // Handle interruptions (phone calls, etc.)
    session.interruptionEventStream.listen((event) {
      if (event.begin) {
        pause();
      } else {
        if (event.type == AudioInterruptionType.pause) {
          resume();
        }
      }
    });

    // Handle becoming noisy (headphones unplugged)
    session.becomingNoisyEventStream.listen((_) {
      pause();
    });
  }

  // Method to play song
  void play() async {
    try {
      String path = _playlist[_currentSongIndex!].audioPath;
      
      await _audioPlayer.setAsset(path);
      await _audioPlayer.play();
      
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      print("Error playing audio: $e");
    }
  }

  // Method to pause
  void pause() async {
    await _audioPlayer.pause();
    _isPlaying = false;
    notifyListeners();
  }

  // Method to resume
  void resume() async {
    await _audioPlayer.play();
    _isPlaying = true;
    notifyListeners();
  }

  // Method pause or resume
  void pauseOrResume() async {
    if (isPlaying) {
      pause();
    } else {
      resume();
    }
    notifyListeners();
  }

  // Seek the position in the current song
  void seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  // Method to play next song
  void playNextSong() {
    if (_currentSongIndex != null) {
      if (_currentSongIndex! < _playlist.length - 1) {
        currentSongIndex = _currentSongIndex! + 1;
      } else {
        currentSongIndex = 0;
      }
    }
  }

  // Method to play previous song
  void playPrevious() async {
    if (_currentDuration.inSeconds > 2) {
      seek(Duration.zero);
    } else {
      if (_currentSongIndex! > 0) {
        currentSongIndex = _currentSongIndex! - 1;
      } else {
        currentSongIndex = _playlist.length - 1;
      }
    }
  }

  // Listen to duration
  void listenToDuration() {
    // Listen for total duration
    _audioPlayer.durationStream.listen((newDuration) {
      _totalDuration = newDuration ?? Duration.zero;
      notifyListeners();
    });

    // Current duration
    _audioPlayer.positionStream.listen((newPosition) {
      _currentDuration = newPosition;
      notifyListeners();
    });

    // Listen for player state changes
    _audioPlayer.playerStateStream.listen((playerState) {
      _isPlaying = playerState.playing;
      
      // Auto-play next song when current song completes
      if (playerState.processingState == ProcessingState.completed) {
        playNextSong();
      }
      
      notifyListeners();
    });
  }

  // Getters
  List<Song> get playlist => _playlist;
  int? get currentSongIndex => _currentSongIndex;
  Duration get currentDuration => _currentDuration;
  Duration get totalDuration => _totalDuration;
  bool get isPlaying => _isPlaying;

  // Setter
  set currentSongIndex(int? newIndex) {
    _currentSongIndex = newIndex;
    if (newIndex != null) {
      play();
    }
    notifyListeners();
  }

  // Dispose audio player when done
  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}