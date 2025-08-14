
import 'package:music_app/data/source/source.dart';
import '../model/song.dart';

abstract interface class Repository { 
  //Một giao diện InterFace dùng từ khóa abstract interface (mới của DART)

  Future<List<Song>?> loadData();   
//khai baos 1 phương thức :
//+loadData() trả về Future chứa danh sách  bài hát List<Song>? 
//? nghĩa là có thể là null
//đây là lớp cha trừu tượng để cói thể implenment nhiều repository khách nhau

}
class DefaultRepository implements Repository { //tạo 1 class kế thừa (implenments) từ interface Repository .
final _localDataSource = LocalDataSource(); 
final _remoteDataSource = RemoteDataSource();
//Tạo 2 instance :
// + _local... : Láy dữ liệu từ local 
// + _remote... : Lấy dữ liệu từ API  qua mạng

 @override
Future<List<Song>?> loadData() async {
  List<Song> songs = [];

  try {
    final remoteSongs = await _remoteDataSource.loadData();
    if (remoteSongs != null) {
      songs.addAll(remoteSongs);
    } else {
      final localSongs = await _localDataSource.loadData();
      if (localSongs != null) {
        songs.addAll(localSongs);
      }
    }
  } catch (e) {
    // Nếu có lỗi (do API không truy cập được), fallback sang local
    final localSongs = await _localDataSource.loadData();
    if (localSongs != null) {
      songs.addAll(localSongs);
    }
  }

  return songs;
}


}