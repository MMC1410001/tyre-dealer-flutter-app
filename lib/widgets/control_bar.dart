// import 'package:flutter/material.dart';
// import 'package:livekit_client/livekit_client.dart' as livekit;
// import 'package:permission_handler/permission_handler.dart';
// import 'package:provider/provider.dart';
// // import 'package:permission_handler/permission_handler.dart';
// import '../services/token_service.dart';
// import 'package:livekit_components/livekit_components.dart';

// enum Configuration { disconnected, connected, transitioning }

// class ControlBar extends StatefulWidget {
//   const ControlBar({super.key});

//   @override
//   State<ControlBar> createState() => _ControlBarState();
// }

// class _ControlBarState extends State<ControlBar> {
//   bool isConnecting = false;
//   bool isDisconnecting = false;
//   String? _connectionError;

//   Configuration get currentConfiguration {
//     if (isConnecting || isDisconnecting) {
//       return Configuration.transitioning;
//     }

//     final roomContext = context.read<RoomContext>();
//     if (roomContext.room.connectionState == livekit.ConnectionState.disconnected) {
//       return Configuration.disconnected;
//     } else {
//       return Configuration.connected;
//     }
//   }

//   Future<bool> _checkAndRequestPermissions() async {
//     final micPermission = await Permission.microphone.request();

//     if (micPermission != PermissionStatus.granted) {
//       if (mounted) {
//         _showPermissionDialog();
//       }
//       return false;
//     }

//     return true;
//   }

//   void _showPermissionDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Microphone Permission Required'),
//         content: const Text(
//           'Please grant microphone permission to use the voice assistant. '
//           'You can enable it in your device settings.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//               openAppSettings();
//             },
//             child: const Text('Settings'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showErrorDialog(String error) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Connection Error'),
//         content: Text('Failed to connect to voice assistant:\n\n$error'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('OK'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _setupRoomEventListeners(RoomContext roomContext) {
//     // Listen for participant connections (agent joining)
//     roomContext.room.events.on<livekit.ParticipantConnectedEvent>((event) {
//       debugPrint('Participant connected: ${event.participant.identity}');
//       if (event.participant.identity.startsWith('agent-')) {
//         debugPrint('🤖 Healthcare agent joined the room!');
//         // Show snackbar when agent joins
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('🤖 Healthcare assistant is now available'),
//               backgroundColor: Colors.green,
//               duration: Duration(seconds: 2),
//             ),
//           );
//         }
//       }
//     });

//     // Listen for participant disconnections
//     roomContext.room.events.on<livekit.ParticipantDisconnectedEvent>((event) {
//       debugPrint('Participant disconnected: ${event.participant.identity}');
//       if (event.participant.identity.startsWith('agent-')) {
//         debugPrint('🤖 Healthcare agent left the room');
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('🤖 Healthcare assistant disconnected'),
//               backgroundColor: Colors.orange,
//               duration: Duration(seconds: 2),
//             ),
//           );
//         }
//       }
//     });

//     // Listen for track publications
//     roomContext.room.events.on<livekit.TrackPublishedEvent>((event) {
//       debugPrint('Track published: ${event.publication.kind} by ${event.participant.identity}');
//     });

//     // Listen for track subscriptions
//     roomContext.room.events.on<livekit.TrackSubscribedEvent>((event) {
//       debugPrint('Track subscribed: ${event.track.kind} from ${event.participant.identity}');
//     });

//     // // Listen for connection quality changes
//     // roomContext.room.events.on<livekit.ConnectionQualityChangedEvent>((event) {
//     //   debugPrint('Connection quality: ${event.quality} for ${event.participant.identity}');
//     // });

//     // Listen for room connection state changes
//     roomContext.room.events.on<livekit.RoomEvent>((event) {
//       debugPrint('Room event: ${event.runtimeType}');
//     });
//   }

//   Future<void> connect() async {
//     // Check permissions first
//     final hasPermissions = await _checkAndRequestPermissions();
//     if (!hasPermissions) return;

//     final roomContext = context.read<RoomContext>();
//     final tokenService = context.read<TokenService>();

//     setState(() {
//       isConnecting = true;
//       _connectionError = null;
//     });

//     try {
//       // Generate room and participant names
//       final timestamp = DateTime.now().millisecondsSinceEpoch;
//       final roomName = 'healthcare-room-6637';
//       final participantName = 'patient-6637';

//       debugPrint('🔄 Connecting to room: $roomName as $participantName');

//       // Get connection details from token service
//       final connectionDetails = await tokenService.fetchConnectionDetails(
//         roomName: roomName,
//         participantName: participantName,
//       );

//       if (connectionDetails == null) {
//         throw Exception('Failed to get connection details from server. Please check if the backend is running.');
//       }

//       debugPrint('✅ Got connection details: ${connectionDetails.toString()}');

//       // Connect to the LiveKit room with timeout
//       await roomContext.connect(
//         url: connectionDetails.serverUrl,
//         token: connectionDetails.participantToken,
//         // options: const ConnectOptions(
//         //   autoSubscribe: true,
//         //   publishOnlyMode: false,
//         // ),
//       ).timeout(const Duration(seconds: 15));

//       debugPrint('✅ Connected to LiveKit room');

//       // Setup event listeners
//       _setupRoomEventListeners(roomContext);

//       // Enable the microphone after connecting
//       await roomContext.localParticipant?.setMicrophoneEnabled(true);
//       debugPrint('✅ Microphone enabled');

//       // Wait a moment for the agent to potentially join
//       await Future.delayed(const Duration(seconds: 2));

//       // Check if agent is in the room
//       final agentParticipants = roomContext.room.remoteParticipants.values
//           .where((p) => p.identity.startsWith('agent-'))
//           .toList();

//       if (agentParticipants.isNotEmpty) {
//         debugPrint('🤖 Found ${agentParticipants.length} agent(s) in the room');
//       } else {
//         debugPrint('⚠️ No agents found in the room yet. They should join shortly.');
//       }

//     } catch (error) {
//       setState(() {
//         _connectionError = error.toString();
//       });
//       debugPrint('❌ Connection error: $error');

//       if (mounted) {
//         _showErrorDialog(error.toString());
//       }
//     } finally {
//       setState(() {
//         isConnecting = false;
//       });
//     }
//   }

//   Future<void> disconnect() async {
//     final roomContext = context.read<RoomContext>();

//     setState(() {
//       isDisconnecting = true;
//     });

//     try {
//       await roomContext.disconnect();
//       debugPrint('✅ Disconnected from room');
//     } catch (error) {
//       debugPrint('❌ Disconnect error: $error');
//     } finally {
//       setState(() {
//         isDisconnecting = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         // Error display
//         if (_connectionError != null)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(12),
//             margin: const EdgeInsets.only(bottom: 16),
//             decoration: BoxDecoration(
//               color: Colors.red.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: Colors.red.withOpacity(0.3)),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'Connection Error:',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     color: Colors.red,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   _connectionError!,
//                   style: const TextStyle(color: Colors.red),
//                 ),
//               ],
//             ),
//           ),

//         // Control buttons
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Builder(builder: (context) {
//               switch (currentConfiguration) {
//                 case Configuration.disconnected:
//                   return ConnectButton(onPressed: connect);

//                 case Configuration.connected:
//                   return Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const AudioControls(),
//                       const SizedBox(width: 16),
//                       DisconnectButton(onPressed: disconnect),
//                     ],
//                   );

//                 case Configuration.transitioning:
//                   return TransitionButton(isConnecting: isConnecting);
//               }
//             }),
//           ],
//         ),
//       ],
//     );
//   }
// }

// class ConnectButton extends StatelessWidget {
//   final VoidCallback onPressed;

//   const ConnectButton({super.key, required this.onPressed});

//   @override
//   Widget build(BuildContext context) {
//     return ElevatedButton.icon(
//       onPressed: onPressed,
//       icon: const Icon(Icons.mic),
//       label: const Text('Start Healthcare Consultation'),
//       style: ElevatedButton.styleFrom(
//         backgroundColor: Theme.of(context).colorScheme.primary,
//         foregroundColor: Theme.of(context).colorScheme.onPrimary,
//         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//       ),
//     );
//   }
// }

// class DisconnectButton extends StatelessWidget {
//   final VoidCallback onPressed;

//   const DisconnectButton({super.key, required this.onPressed});

//   @override
//   Widget build(BuildContext context) {
//     return ElevatedButton.icon(
//       onPressed: onPressed,
//       icon: const Icon(Icons.call_end),
//       label: const Text('End Session'),
//       style: ElevatedButton.styleFrom(
//         backgroundColor: Colors.red,
//         foregroundColor: Colors.white,
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//       ),
//     );
//   }
// }

// class TransitionButton extends StatelessWidget {
//   final bool isConnecting;

//   const TransitionButton({super.key, required this.isConnecting});

//   @override
//   Widget build(BuildContext context) {
//     return ElevatedButton.icon(
//       onPressed: null,
//       icon: const SizedBox(
//         width: 16,
//         height: 16,
//         child: CircularProgressIndicator(
//           strokeWidth: 2,
//           valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//         ),
//       ),
//       label: Text(isConnecting ? 'Connecting...' : 'Disconnecting...'),
//       style: ElevatedButton.styleFrom(
//         backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.7),
//         foregroundColor: Theme.of(context).colorScheme.onPrimary,
//         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//       ),
//     );
//   }
// }

// class AudioControls extends StatelessWidget {
//   const AudioControls({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<RoomContext>(
//       builder: (context, roomContext, _) => MediaDeviceContextBuilder(
//         builder: (context, roomCtx, mediaDeviceCtx) {
//           return Container(
//             height: 50,
//             padding: const EdgeInsets.symmetric(horizontal: 8),
//             decoration: BoxDecoration(
//               color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(25),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 MicrophoneSelectButton(
//                   selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
//                   selectedOverlayColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
//                   iconColor: Theme.of(context).colorScheme.primary,
//                   titleWidget: ParticipantSelector(
//                     filter: (identifier) => identifier.isAudio && identifier.isLocal,
//                     builder: (context, identifier) {
//                       return Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           const Icon(Icons.mic, size: 20),
//                           const SizedBox(width: 8),
//                           AudioVisualizerWidget(
//                             options: AudioVisualizerWidgetOptions(
//                               width: 3,
//                               spacing: 2,
//                               minHeight: 4,
//                               maxHeight: 20,
//                               color: Theme.of(context).colorScheme.primary,
//                             ),
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

//control_bar.dart
import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart' as livekit;
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
// import 'package:permission_handler/permission_handler.dart';
import '../services/token_service.dart';
import 'package:livekit_components/livekit_components.dart';
import 'package:lottie/lottie.dart';

// Add these constants at the top of the file, after the imports
class AnimationPaths {
  static const String aiStart = 'assets/animations/ai-start.json';
  static const String aiConnecting = 'assets/animations/ai-connecting.json';
  // static const String disconnecting = 'assets/animations/disconnecting.json';
}

enum Configuration { disconnected, connected, transitioning }

class ControlBar extends StatefulWidget {
  const ControlBar({super.key});

  @override
  State<ControlBar> createState() => _ControlBarState();
}

class _ControlBarState extends State<ControlBar> {
  bool isConnecting = false;
  bool isDisconnecting = false;
  String? _connectionError;

  Configuration get currentConfiguration {
    if (isConnecting || isDisconnecting) {
      return Configuration.transitioning;
    }

    final roomContext = context.read<RoomContext>();
    if (roomContext.room.connectionState ==
        livekit.ConnectionState.disconnected) {
      return Configuration.disconnected;
    } else {
      return Configuration.connected;
    }
  }

  Future<bool> _checkAndRequestPermissions() async {
    final micPermission = await Permission.microphone.request();

    if (micPermission != PermissionStatus.granted) {
      if (mounted) {
        _showPermissionDialog();
      }
      return false;
    }

    return true;
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Microphone Access',
          style: TextStyle(color: Colors.white.withOpacity(0.9)),
        ),
        content: Text(
          'Voice assistant needs microphone access to hear you.',
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.white.withOpacity(0.6)),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: const Text(
              'Settings',
              style: TextStyle(color: Color(0xFF00D4FF)),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Connection Error',
          style: TextStyle(color: Colors.white.withOpacity(0.9)),
        ),
        content: Text(
          error,
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'OK',
              style: TextStyle(color: Color(0xFF00D4FF)),
            ),
          ),
        ],
      ),
    );
  }

  void _setupRoomEventListeners(RoomContext roomContext) {
    // Listen for participant connections (agent joining)
    roomContext.room.events.on<livekit.ParticipantConnectedEvent>((event) {
      debugPrint('Participant connected: ${event.participant.identity}');
      if (event.participant.identity.startsWith('agent-')) {
        debugPrint('🤖 Healthcare agent joined the room!');
        // Show snackbar when agent joins
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Assistant ready'),
              backgroundColor: const Color(0xFF00FF88),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    });

    // Listen for participant disconnections
    roomContext.room.events.on<livekit.ParticipantDisconnectedEvent>((event) {
      debugPrint('Participant disconnected: ${event.participant.identity}');
      if (event.participant.identity.startsWith('agent-')) {
        debugPrint('🤖 Healthcare agent left the room');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Assistant disconnected'),
              backgroundColor: const Color(0xFF666666),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    });

    // Listen for track publications
    roomContext.room.events.on<livekit.TrackPublishedEvent>((event) {
      debugPrint(
          'Track published: ${event.publication.kind} by ${event.participant.identity}');
    });

    // Listen for track subscriptions
    roomContext.room.events.on<livekit.TrackSubscribedEvent>((event) {
      debugPrint(
          'Track subscribed: ${event.track.kind} from ${event.participant.identity}');
    });

    // // Listen for connection quality changes
    // roomContext.room.events.on<livekit.ConnectionQualityChangedEvent>((event) {
    //   debugPrint('Connection quality: ${event.quality} for ${event.participant.identity}');
    // });

    // Listen for room connection state changes
    roomContext.room.events.on<livekit.RoomEvent>((event) {
      debugPrint('Room event: ${event.runtimeType}');
    });
  }

  Future<void> connect() async {
    // Check permissions first
    final hasPermissions = await _checkAndRequestPermissions();
    if (!hasPermissions) return;

    final roomContext = context.read<RoomContext>();
    final tokenService = context.read<TokenService>();

    setState(() {
      isConnecting = true;
      _connectionError = null;
    });

    try {
      // Generate room and participant names
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      const roomName = 'healthcare-room-6637';
      const participantName = 'patient-6637';

      debugPrint('🔄 Connecting to room: $roomName as $participantName');

      // Get connection details from token service
      final connectionDetails = await tokenService.fetchConnectionDetails(
        roomName: roomName,
        participantName: participantName,
      );

      if (connectionDetails == null) {
        throw Exception(
            'Failed to get connection details from server. Please check if the backend is running.');
      }

      debugPrint('✅ Got connection details: ${connectionDetails.toString()}');

      // Connect to the LiveKit room with timeout
      await roomContext
          .connect(
            url: connectionDetails.serverUrl,
            token: connectionDetails.participantToken,
            // options: const ConnectOptions(
            //   autoSubscribe: true,
            //   publishOnlyMode: false,
            // ),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('✅ Connected to LiveKit room');

      // Setup event listeners
      _setupRoomEventListeners(roomContext);

      // Enable the microphone after connecting
      await roomContext.localParticipant?.setMicrophoneEnabled(true);
      debugPrint('✅ Microphone enabled');

      // Wait a moment for the agent to potentially join
      await Future.delayed(const Duration(seconds: 2));

      // Check if agent is in the room
      final agentParticipants = roomContext.room.remoteParticipants.values
          .where((p) => p.identity.startsWith('agent-'))
          .toList();

      if (agentParticipants.isNotEmpty) {
        debugPrint('🤖 Found ${agentParticipants.length} agent(s) in the room');
      } else {
        debugPrint(
            '⚠️ No agents found in the room yet. They should join shortly.');
      }
    } catch (error) {
      setState(() {
        _connectionError = error.toString();
      });
      debugPrint('❌ Connection error: $error');

      if (mounted) {
        _showErrorDialog(error.toString());
      }
    } finally {
      setState(() {
        isConnecting = false;
      });
    }
  }

  Future<void> disconnect() async {
    final roomContext = context.read<RoomContext>();

    setState(() {
      isDisconnecting = true;
    });

    try {
      await roomContext.disconnect();
      debugPrint('✅ Disconnected from room');
    } catch (error) {
      debugPrint('❌ Disconnect error: $error');
    } finally {
      setState(() {
        isDisconnecting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Minimal Error Display
          if (_connectionError != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF331111),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: const Color(0xFFFF4444).withOpacity(0.3)),
              ),
              child: Text(
                _connectionError!,
                style: const TextStyle(
                  color: Color(0xFFFF4444),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ),

          // Control buttons
          Builder(builder: (context) {
            switch (currentConfiguration) {
              case Configuration.disconnected:
                return ConnectButton(onPressed: connect);

              case Configuration.connected:
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AudioControls(),
                    const SizedBox(width: 20),
                    DisconnectButton(onPressed: disconnect),
                  ],
                );

              case Configuration.transitioning:
                return TransitionButton(isConnecting: isConnecting);
            }
          }),
        ],
      ),
    );
  }
}
// ... existing code ...

class ConnectButton extends StatelessWidget {
  final VoidCallback onPressed;

  const ConnectButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Lottie animation
          SizedBox(
            height: 280,
            child: Lottie.asset(
              AnimationPaths.aiStart,
              fit: BoxFit.contain,
              animate: true,
            ),
          ),
          // const SizedBox(height: 16),
          // Text and icon
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Tap to speak',
                style: TextStyle(
                  color:
                      const Color.fromARGB(255, 97, 118, 255).withOpacity(0.9),
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.mic,
                color: Color.fromARGB(255, 97, 118, 255),
                size: 18,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ... existing code ...
// ... existing code ...

class TransitionButton extends StatelessWidget {
  final bool isConnecting;

  const TransitionButton({super.key, required this.isConnecting});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Lottie animation
        SizedBox(
          height: 300,
          child: Lottie.asset(
            isConnecting ? AnimationPaths.aiConnecting : AnimationPaths.aiStart,
            fit: BoxFit.contain,
            animate: true,
          ),
        ),
        const SizedBox(height: 16),
        // Text and icon
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.mic,
              color: Color.fromARGB(255, 97, 118, 255),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              isConnecting ? 'Connecting...' : 'Ending...',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ... existing code ...
class DisconnectButton extends StatelessWidget {
  final VoidCallback onPressed;

  const DisconnectButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(
          color: const Color(0xFF333333),
          width: 1,
        ),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white.withOpacity(0.8),
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
          ),
        ),
        child: const Icon(Icons.call_end, size: 20),
      ),
    );
  }
}

class AudioControls extends StatelessWidget {
  const AudioControls({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<RoomContext>(
      builder: (context, roomContext, _) => MediaDeviceContextBuilder(
        builder: (context, roomCtx, mediaDeviceCtx) {
          return Container(
            height: 46,

            // padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF333333),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MicrophoneSelectButton(
                  selectedColor: const Color(0xFF00D4FF).withOpacity(0.1),
                  selectedOverlayColor:
                      const Color(0xFF00D4FF).withOpacity(0.1),
                  iconColor: const Color(0xFF00D4FF),
                  titleWidget: ParticipantSelector(
                    filter: (identifier) =>
                        identifier.isAudio && identifier.isLocal,
                    builder: (context, identifier) {
                      return const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Icon(
                          //   Icons.mic,
                          //   size: 18,
                          //   color: const Color(0xFF00D4FF),
                          // ),
                          // const SizedBox(width: 8),
                          SizedBox(
                            width: 40,
                            height: 20,
                            child: AudioVisualizerWidget(
                              options: AudioVisualizerWidgetOptions(
                                width: 2,
                                spacing: 1,
                                minHeight: 2,
                                maxHeight: 16,
                                color: Color(0xFF00D4FF),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
