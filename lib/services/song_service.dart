import '../models/song.dart';

class SongService {
  static List<Song> _songs = [];

  static List<Song> get songs => _songs;

  static void initializeDefaultSongs() {
    _songs = [
      Song(
        id: '1',
        title: 'Amazing Grace',
        lyrics: '''Amazing grace, how sweet the sound
That saved a wretch like me
I once was lost, but now am found
Was blind, but now I see

'Twas grace that taught my heart to fear
And grace my fears relieved
How precious did that grace appear
The hour I first believed''',
        category: 'Hymne',
      ),
      Song(
        id: '2',
        title: 'How Great Thou Art',
        lyrics: '''O Lord my God, when I in awesome wonder
Consider all the worlds thy hands have made
I see the stars, I hear the rolling thunder
Thy power throughout the universe displayed

Then sings my soul, my Savior God, to thee
How great thou art, how great thou art
Then sings my soul, my Savior God, to thee
How great thou art, how great thou art''',
        category: 'Louange',
      ),
    ];
  }

  static void addSong(Song song) {
    _songs.add(song);
  }

  static void removeSong(String id) {
    _songs.removeWhere((song) => song.id == id);
  }
}