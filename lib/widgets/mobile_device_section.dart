import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Custom DevicePreview tool section that mirrors the default Device section
/// but restricts the model picker to iOS and Android only (removing macOS,
/// windows, linux, and Custom tabs).
class MobileDeviceSection extends StatelessWidget {
  const MobileDeviceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final deviceName = context.select(
      (DevicePreviewStore store) => store.deviceInfo.name,
    );
    final deviceIdentifier = context.select(
      (DevicePreviewStore store) => store.deviceInfo.identifier,
    );
    final canRotate = context.select(
      (DevicePreviewStore store) => store.deviceInfo.rotatedSafeAreas != null,
    );
    final orientation = context.select(
      (DevicePreviewStore store) => store.data.orientation,
    );
    final isVirtualKeyboardVisible = context.select(
      (DevicePreviewStore store) => store.data.isVirtualKeyboardVisible,
    );
    final isFrameVisible = context.select(
      (DevicePreviewStore store) => store.data.isFrameVisible,
    );

    return ToolPanelSection(
      title: 'Device',
      children: [
        ListTile(
          key: const Key('model'),
          title: const Text('Model'),
          subtitle: Text(deviceName),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                deviceIdentifier.platform == TargetPlatform.iOS
                    ? Icons.apple
                    : Icons.android,
                size: 18,
              ),
              const SizedBox(width: 8),
              Icon(
                deviceIdentifier.type == DeviceType.tablet
                    ? Icons.tablet_mac
                    : Icons.phone_iphone,
                size: 18,
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          onTap: () {
            final theme = Theme.of(context);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => Theme(
                  data: theme,
                  child: const _MobileDeviceModelPicker(),
                ),
              ),
            );
          },
        ),
        if (canRotate)
          ListTile(
            key: const Key('orientation'),
            title: const Text('Orientation'),
            subtitle: Text(
              orientation == Orientation.landscape ? 'Landscape' : 'Portrait',
            ),
            trailing: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              transformAlignment: Alignment.center,
              transform: Matrix4.rotationZ(
                orientation == Orientation.landscape ? 2.35 : 0.75,
              ),
              child: const Icon(Icons.screen_rotation),
            ),
            onTap: () => context.read<DevicePreviewStore>().rotate(),
          ),
        ListTile(
          key: const Key('frame'),
          title: const Text('Frame visibility'),
          subtitle: Text(isFrameVisible ? 'Visible' : 'Hidden'),
          trailing: Opacity(
            opacity: isFrameVisible ? 1.0 : 0.3,
            child: Icon(
              isFrameVisible
                  ? Icons.border_outer_rounded
                  : Icons.border_clear_rounded,
            ),
          ),
          onTap: () => context.read<DevicePreviewStore>().toggleFrame(),
        ),
        ListTile(
          key: const Key('keyboard'),
          title: const Text('Virtual keyboard preview'),
          subtitle: Text(isVirtualKeyboardVisible ? 'Visible' : 'Hidden'),
          trailing: Opacity(
            opacity: isVirtualKeyboardVisible ? 1.0 : 0.3,
            child: Icon(
              isVirtualKeyboardVisible
                  ? Icons.keyboard
                  : Icons.keyboard_outlined,
            ),
          ),
          onTap: () =>
              context.read<DevicePreviewStore>().toggleVirtualKeyboard(),
        ),
      ],
    );
  }
}

const _mobilePlatforms = <TargetPlatform>[
  TargetPlatform.iOS,
  TargetPlatform.android,
];

class _MobileDeviceModelPicker extends StatefulWidget {
  const _MobileDeviceModelPicker();

  @override
  State<_MobileDeviceModelPicker> createState() =>
      _MobileDeviceModelPickerState();
}

class _MobileDeviceModelPickerState extends State<_MobileDeviceModelPicker>
    with SingleTickerProviderStateMixin {
  late final TabController _controller = TabController(
    vsync: this,
    length: _mobilePlatforms.length,
    initialIndex: () {
      final platform =
          context.read<DevicePreviewStore>().deviceInfo.identifier.platform;
      final index = _mobilePlatforms.indexOf(platform);
      return index >= 0 ? index : 0;
    }(),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Device model'),
        bottom: TabBar(
          controller: _controller,
          tabs: _mobilePlatforms
              .map(
                (p) => Tab(
                  icon: Icon(
                    p == TargetPlatform.iOS ? Icons.apple : Icons.android,
                  ),
                  text: p.name,
                ),
              )
              .toList(),
        ),
      ),
      body: TabBarView(
        controller: _controller,
        children: _mobilePlatforms
            .map((p) => _PlatformDeviceList(platform: p))
            .toList(),
      ),
    );
  }
}

class _PlatformDeviceList extends StatelessWidget {
  const _PlatformDeviceList({required this.platform});

  final TargetPlatform platform;

  @override
  Widget build(BuildContext context) {
    final devices = context.select(
      (DevicePreviewStore store) => store.devices
          .where((d) => d.identifier.platform == platform)
          .toList()
        ..sort((a, b) {
          final widthCompare = a.screenSize.width.compareTo(b.screenSize.width);
          return widthCompare != 0
              ? widthCompare
              : a.screenSize.height.compareTo(b.screenSize.height);
        }),
    );

    final selectedId = context.select(
      (DevicePreviewStore store) => store.deviceInfo.identifier,
    );

    return ListView.builder(
      itemCount: devices.length,
      itemBuilder: (context, index) {
        final info = devices[index];
        final isSelected = info.identifier == selectedId;
        return ListTile(
          selected: isSelected,
          leading: Icon(
            info.identifier.type == DeviceType.tablet
                ? Icons.tablet_mac
                : Icons.phone_iphone,
          ),
          title: Text(info.name),
          subtitle: Text(
            '${info.screenSize.width}x${info.screenSize.height} @${info.pixelRatio}',
            style: const TextStyle(fontSize: 10),
          ),
          trailing: isSelected ? const Icon(Icons.check_rounded) : null,
          onTap: () {
            context.read<DevicePreviewStore>().selectDevice(info.identifier);
          },
        );
      },
    );
  }
}
