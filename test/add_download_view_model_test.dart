import 'package:faria2/ui/viewmodels/add_download_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('submit rejects empty links and keeps the dialog open', () {
    final viewModel = AddDownloadViewModel(defaultDir: '/tmp/downloads');
    addTearDown(viewModel.dispose);

    expect(viewModel.submit(), isNull);
    expect(viewModel.error, contains('请输入下载链接'));
  });

  test('submit trims links and builds an add request', () {
    final viewModel = AddDownloadViewModel(defaultDir: '/tmp/downloads');
    addTearDown(viewModel.dispose);
    viewModel.links.text = ' https://a.example/file.iso \n\n';
    viewModel.out.text = ' file.iso ';

    final request = viewModel.submit();

    expect(request, isNotNull);
    expect(request!.inputs, <String>['https://a.example/file.iso']);
    expect(request.dir, '/tmp/downloads');
    expect(request.out, 'file.iso');
  });

  test('a picked torrent path is appended to the links field', () {
    final viewModel = AddDownloadViewModel(defaultDir: '/tmp/downloads');
    addTearDown(viewModel.dispose);
    viewModel.links.text = 'https://a.example/file.iso';

    viewModel.addPickedPath('/tmp/downloads/example.torrent');

    expect(
      viewModel.links.text,
      'https://a.example/file.iso\n/tmp/downloads/example.torrent',
    );
  });
}
