import 'package:flutter/material.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<AssetEntity> selectedAssets = [];

  // Pick images/videos
  Future<void> pickAssets() async {
    final result = await AssetPicker.pickAssets(
      context,
      pickerConfig: const AssetPickerConfig(
        requestType: RequestType.all, // images & videos
        maxAssets: 100,
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() => selectedAssets = result);
      _showPreviewDialog();
    }
  }

  // Show dialog preview
  void _showPreviewDialog() {
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return Dialog(
            insetPadding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.maxFinite,
              height: MediaQuery.of(context).size.height * 0.7,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      "Preview Selected Assets",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: selectedAssets.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                      itemBuilder: (_, index) {
                        final asset = selectedAssets[index];
                        return Stack(
                          children: [
                            AssetEntityImage(
                              asset,
                              isOriginal: false,
                              fit: BoxFit.cover,
                              thumbnailSize: const ThumbnailSize.square(200),
                            ),
                            if (asset.type == AssetType.video)
                              const Positioned(
                                bottom: 4,
                                right: 4,
                                child: Icon(
                                  Icons.videocam,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () {
                                  selectedAssets.removeAt(index);
                                  setStateDialog(() {}); // update dialog
                                  setState(() {}); // update main grid
                                },
                                child: const Icon(
                                  Icons.cancel,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.cloud_upload),
                      label: const Text("Upload"),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 45),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assets Upload')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: selectedAssets.isEmpty
            ? const Center(child: Text("No assets selected"))
            : GridView.builder(
                itemCount: selectedAssets.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (_, index) {
                  final asset = selectedAssets[index];

                  return Stack(
                    children: [
                      AssetEntityImage(
                        asset,
                        isOriginal: false,
                        fit: BoxFit.cover,
                        thumbnailSize: const ThumbnailSize.square(200),
                      ),
                      if (asset.type == AssetType.video)
                        const Positioned(
                          bottom: 4,
                          right: 4,
                          child: Icon(
                            Icons.videocam,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                    ],
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: pickAssets,
        icon: const Icon(Icons.add),
        label: const Text('Add Assets'),
      ),
    );
  }
}
