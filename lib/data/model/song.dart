class Song {
  Song({
    required this.id ,
   required this.album , 
   required this.artist , 
   required this.duration , 
   required this.image , 
   required this.source ,
   required this.title
   }); // Đây là constructor yêu cầu tất cả các trường điều phải có
// required dùng cho named parameters
  factory Song.fromJson(Map<String , dynamic> map)
  {
    return Song(
      id: map['id'],
      title: map['title'],
      album: map['album'],
      artist: map['artist'],
      source: map['source'],
      image: map['image'],
      duration: map['duration'],
    ); //FACTORY giúp tạo đối tượng từ Json 
    //Map là 1 dòng dữ liệu từ Json tương ứng với một bài hát
  }

  String id; //KHAI BÁO CÁC THUỘC TÍNH
  String title ; 
  String album;
  String artist;
  String source ; 
  String image ; 
  int duration;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Song && runtimeType == other.runtimeType && id == other.id;

      @override
  int get hashCode => id.hashCode; 

  @override
  String toString() {
    return 'Song{id: $id , title: $title , album: $album , artist:$artist , source : $source , image : $image , duration: $duration}';
  }
  
}