import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:music_app/data/model/song.dart';
import 'package:music_app/ui/discovery/discovery.dart';
import 'package:music_app/ui/home/viewmodel.dart';
import 'package:music_app/ui/now_playing/playing.dart';
import 'package:music_app/ui/settings/settings.dart';
import 'package:music_app/ui/user/user.dart';

class MusicApp extends StatelessWidget {
  //Khai báo lớp MusicApp kế thừa từ StatelessWidget-tức là widget này k thay đổi
  //trang thái trong suốt vòng đời của nó
  const MusicApp({super.key});
  //hàm khởi tạo có tham số key , dc dùng để phân biệt widget trong cây widget
  //dấu const cho bt đây là widget bất biến

  @override // ghi đè phương thức build của lớp cha StatelessWidget
  Widget build(BuildContext context) {
    // Hàm build tạo UI mỗi khi widget dc vẽ lại
    return MaterialApp(
      title: 'Music App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.grey),
        useMaterial3: true,
      ),
      home:
          MusicHomePage(), // màn hình chính khi app khởi động là MusicHomePage
      debugShowCheckedModeBanner: false,
    );
  }
}

class MusicHomePage extends StatefulWidget {
  //sử dụng Widget có thể thay đổi
  const MusicHomePage({super.key});

  @override
  State<MusicHomePage> createState() => _MusicHomePageState();
  //Tạo state cho lớp ,để quản lý trạng thái widget
}

class _MusicHomePageState extends State<MusicHomePage> {
  //Lớp con quản lý trạng thái cho MusicHomePage
  final List<Widget> _tabs = [
    const HomeTab(),
    const DiscoveryTab(),
    const AccountTab(),
    const SettingsTab(),
    //Danh sách 4 widget tương đương với 4 tab trong thanh điều hướng.
    //dùng const để tối ưu hiệu xuất widget k đổi
  ];
  @override
  Widget build(BuildContext context) {
    // giao diện chính của MusicHomePage
    return CupertinoPageScaffold(
      // sử dụng giao điện IOS
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Music App'), // Thanh tiêu đề IÓ ở trên cũng với tiêu đề
      ),
      child: CupertinoTabScaffold(
        //Cho phép tạo giao diện dạng nhiều tab
        //(Tab bar dưới cùng)
        tabBar: CupertinoTabBar(
          // CupertinoTabBar : thanh điều kiển hướng đáy màn hình IOS
          backgroundColor: Theme.of(context).colorScheme.onInverseSurface,
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
            BottomNavigationBarItem(icon: Icon(Icons.album), label: 'Tìm kiếm'),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Thư viên',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Cài đặt',
            ),
            // danh sách các icon và nhãn của từng tab
          ],
        ),

        tabBuilder: (BuildContext context, int index) {
          return _tabs[index];
          // khi ng dùng chọn tab nào , hiển thị widget tương ứng từ danh sách _tabs
        },
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  //Widget hiển thị nội dung của tab đầu tiên
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeTabPage();
  } // trả về HomeTabPage
}

class HomeTabPage extends StatefulWidget {
  // là widget có trạng thái bới vì danh sách bài hát thay đổi theo dữ liệu
  const HomeTabPage({super.key});

  @override
  State<HomeTabPage> createState() => _HomeTabPageState();
  //Tạo lớp Qlý trạng thái _HomeTabPageState
}

class _HomeTabPageState extends State<HomeTabPage> {
  List<Song> songs = []; //songs: danh sách bài hát - rỗng ban đầu
  late MusicAppViewModel _viewModel;
  // viewModel : Qlý logic tải dữ liệu . Khai báo với late để khởi tạo sau
  @override
  void initState() {
    _viewModel = MusicAppViewModel(); // khởi tạo_viewModel
    _viewModel.loadSongs(); // Gọi hàm tải danh sách bài hát
    observerData(); // Gọi hàm để bắt đầu lắng nghe stream dữ liệu
    super.initState(); // sau cùng để đảm bảo khởi tạo đúng thứ tự
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: getBody()); // Trả về Scaffold chứa nội dung phần thân
    //(body) là widget động từ getBody()
  }

  @override
  void dispose() {
    _viewModel.songStream.close();
    super.dispose();
  }

  Widget getBody() {
    bool showLoading = songs.isEmpty;
    if (showLoading) {
      return getProgressBar(); //  nếu danh sách songs rỗng thì hiển thị loading
    } else {
      return getListView(); // nếu có dữ liệu hiển thị danh sách
    }
  }

  Widget getProgressBar() {
    return const Center(
      child:
          CircularProgressIndicator(), // Hiển thị vòng tròn loading ở giữa màn hình
    );
  }

  ListView getListView() {
    return ListView.separated(
      // Hiển thị danh sách bài hát có chia dòng bằng đường kẻ
      itemBuilder: (context, position) {
        return getRow(position); //tạo mỗi dòng bằng getRow(index)
      },

      separatorBuilder: (context, index) {
        return const Divider(
          color: Colors.cyan,
          thickness: 1,
          indent: 24,
          endIndent: 24, //Thêm đường phân cách giữa các item
        );
      },
      itemCount: songs.length,
      shrinkWrap: true,
    ); //đặt số lượng dòng bằng số bài hát trong danh sách
  }

  Widget getRow(int index) {
    return _SongItemSection(parent: this, song: songs[index]);
  }

  void observerData() {
    _viewModel.songStream.stream.listen((songList) {
      setState(() {
        songs.addAll(songList);
        // Khi có bài hát mới , thêm vào danh sách và gọi setState() để vẽ lại màn hình.
      });
    });
  }

  void showBottomSheet() { 
    // Hàm này có nhiệm vụ hiển thị "Button Sheet" là cái bản hiện ở dưới
    showModalBottomSheet(// showModal là hàm fltter dùng để hiễn thị bảng đó
      context: context,
   // context là tham chiếu đến vị trí hiện tại trong widget tree -- bắt buộc phải truyền
      builder: (context) { 
        return ClipRRect(  
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          //ClipRRect bo tròn viền bảng . ở đây chỉ bo tròn góc trên bán kính 16 pixel
          child: Container(
            height: 400,
            color: Colors.grey,// Tạo cái Container là khối chứa nội dung , cao 400px , nền xám
            child: Center(
              child: Column( // Căn giữa , rồi dùng Column để sắp xếp nội dung theo chiều dọc . 
                mainAxisAlignment: MainAxisAlignment.center,
                //Sắp xếp các phần tử con theo trục chính (main axis) , và canh giữa chúng . 
                  
                mainAxisSize: MainAxisSize.min,
                //Yêu cầu column chỉ chiến diện tích nhỏ nhất có thể theo chiều dọc (main axis) 
                //tức là chỉ vừa đủ chứa nội dung bên trong . 
                children: <Widget>[
                  const Text('Bottom sheet'), // Để cái dòng chữ 
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context), 
                    // Nút bấm , khi bấm gọi Navigator.pop để đóng Bottom sheet
                    child: const Text('Close Bottom Sheet'), 
                    // Văn bản hiển thị trên nút :"Close ..." 
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void navigate(Song song) { // Khi chọn bài hát , Chuyển sang NOWPLAYING
    Navigator.push( // Giúp chuyển sang trang mới 
      context,
      CupertinoPageRoute(// CupertinoPageRoute là hiệu ứng chuyển sang trang kiểu IOS
        builder: (context) {
          return NowPlaying(songs: songs, playingSong: song);
        },// 2 dòng naỳ gửi dữ liệu :songs (toàn bộ DS) và playingSong (Bài hát đang bấm vào)
      ),
    );
  }
}

class _SongItemSection extends StatelessWidget { 
  // tạo một widget hiển thị một bài hát trong một danh sách 
  const _SongItemSection({required this.parent, required this.song});
  //Hàm khởi tạo , nhận vào parent là trạng thái của HOME , và song là bài hát cần hiển thị
  final _HomeTabPageState parent;
  final Song song;
  // tạo 2 biến final;
  //parent : dùng để gọi hàm navigate hoặc showBottomSheet của trang cha
  //song : chứa dữ liệu bài hát cụ thể (title,image ...)

  @override
  Widget build(BuildContext context) { 
    return ListTile(// Hàm build tạo giao diện dòng danh sách bài hát

      contentPadding: const EdgeInsets.only(left: 24, right: 8),
      //Khoảng cách lề bên trái 24px ; phải 8px
      leading: FadeInImage.assetNetwork( 
        placeholder: 'assets/itunes_256.png',
        image: song.image,
        //leading là hình ảnh bên trái của dòng ListTile
        //FadeImage.assetNetwork : dùng anh mạng , kèm ảnh tạm placeholder ; khi đang tải
        imageErrorBuilder: (context, error, StackTrace) {
          return Image.asset('assets/itunes_256.png', width: 48, height: 48);
            // nếu mà cái hình bị lỗi hiển thị hình anh mặc định ở file
        },
      ),
      title: Text(song.title), // Hiển thị tiêu đề và nghệ sĩ của bài hát
      subtitle: Text(song.artist),
      trailing: IconButton(
        onPressed: () {
          parent.showBottomSheet();
        },
        icon: const Icon(Icons.more_horiz), 
        // Nút 3 chấm ở bên phải - khi bấm sẽ gọi showBottonSheet từ parent
      ),
      onTap: () {
        parent.navigate(song); 
        // khi bấm vào dòng bài hát sẽ gọi navigate(song) để chuyển san trang Nowplaying
      },
    );
  }
}
