
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:music_app/data/model/song.dart';
import 'package:http/http.dart' as http;
// Dùng thư viên HTTP có thể gọi là Api (get Post)
//Gắn alias http để dễ dùng 

abstract interface class DataSource { //tạo interface 
  Future<List<Song>?> loadData();
  // Nó tạo ra hợp đồng trừu tượng cho các nguồn dữ liệu (DataSource):
  // + RemoteDataSource
  //+ LocalDataSource
  // Tất cả phải có loadData() trả về Future<List<Song>?> 
}
class RemoteDataSource implements DataSource{
  // Cài đặt interface DataSource
  //Chuyên sử lý lấy dữ liệu từ Internet
  @override
  Future<List<Song>?> loadData() async{ //dùng async vì dùng await
  //trả về List<Song>? 

    // GỌI API
    final url ='https://thantrieu.com/resources/braniumapis/songs.json'; 
    //url: Địa chỉ file Json chứa bài hát
    final uri = Uri.parse(url);
    //tạo đôi tượng là uri từ chuỗi
    final response = await http.get(uri);
    //http.get(uri) : gửi yêu cầu từ HTTP GET đến sever
    
    
    if(response.statusCode == 200){ //Nếu gọi API thành công
    final bodyContent = utf8.decode(response.bodyBytes); 
    //Decode nội dung trả về để tránh lỗi kí tự Unicode
    var songWrapper = jsonDecode(bodyContent) as Map;
    //Giải mã chuỗi Json thành map
    var songList = songWrapper['songs'] as List;
    //lấy danh sách bài hát từ key ở "songs"  
    List<Song> songs = songList.map((song)=> Song.fromJson(song)).toList();
    //duyệt từng phần tử Json => gọi song.fromJson => tạo đối tượng Song
    return songs; 
    }else{
      return null; // nếu k thành công thì null
    }
  }

}
class LocalDataSource implements DataSource {
  @override
  Future<List<Song>?> loadData() async {
    final String response = await rootBundle.loadString('assets/songs.json');
    final jsonBody = jsonDecode(response) as Map;
    final songList = jsonBody['songs'] as List;
    List<Song> songs = songList.map((song) => Song.fromJson(song)).toList();
    //duyệt từng phần tử Json => gọi song.fromJson => tạo đối tượng Song
    return songs;   
  }
} 