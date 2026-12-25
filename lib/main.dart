// import 'package:flutter/material.dart' hide ConnectionState;
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:livekit_client/livekit_client.dart';
// import 'package:livekit_components/livekit_components.dart'
//     show RoomContext, TranscriptionBuilder;
// import 'package:provider/provider.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'widgets/participant_widget.dart';
// import 'widgets/control_bar.dart';
// import 'services/token_service.dart';
// import 'widgets/agent_status.dart';
// import 'widgets/transcription_widget.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
  
//   // Request permissions on startup
//   await Permission.microphone.request();
  
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Voice Assistant',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         colorScheme: const ColorScheme.light(
//           primary: Colors.black,
//           secondary: Colors.black,
//           surface: Colors.white,
//         ),
//         useMaterial3: true,
//       ),
//       darkTheme: ThemeData(
//         colorScheme: const ColorScheme.dark(
//           primary: Colors.white,
//           secondary: Colors.white,
//           surface: Colors.black,
//         ),
//         useMaterial3: true,
//       ),
//       themeMode: ThemeMode.system,
//       home: const VoiceAssistant(),
//     );
//   }
// }

// class VoiceAssistant extends StatefulWidget {
//   const VoiceAssistant({super.key});
  
//   @override
//   State<VoiceAssistant> createState() => _VoiceAssistantState();
// }

// class _VoiceAssistantState extends State<VoiceAssistant> {
//   final room = Room(roomOptions: const RoomOptions(enableVisualizer: true));

//   @override
//   void dispose() {
//     room.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (context) => TokenService()),
//         ChangeNotifierProvider(create: (context) => RoomContext(room: room)),
//       ],
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text('Healthcare Voice Assistant'),
//           backgroundColor: Theme.of(context).colorScheme.surface,
//           elevation: 0,
//         ),
//         body: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             children: [
//               // Connection Status
//               Consumer<RoomContext>(
//                 builder: (context, roomCtx, _) {
//                   final isConnected = roomCtx.room.connectionState == 
//                       ConnectionState.connected;
//                   return Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.symmetric(vertical: 8),
//                     decoration: BoxDecoration(
//                       color: isConnected 
//                           ? Colors.green.withOpacity(0.1)
//                           : Colors.orange.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Text(
//                       isConnected ? '🟢 Connected' : '🟡 Disconnected',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         color: isConnected ? Colors.green : Colors.orange,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   );
//                 },
//               ),
              
//               const SizedBox(height: 16),
              
//               // Transcription Widget
//               Expanded(
//                 flex: 3,
//                 child: TranscriptionBuilder(
//                   builder: (context, roomCtx, transcriptions) {
//                     return TranscriptionWidget(
//                       textColor: Theme.of(context).colorScheme.primary,
//                       backgroundColor: Theme.of(context)
//                           .colorScheme
//                           .primary
//                           .withOpacity(0.05),
//                       transcriptions: transcriptions,
//                     );
//                   },
//                 ),
//               ),
              
//               const SizedBox(height: 16),
              
//               // Agent Status Widget
//               const Expanded(
//                 flex: 2,
//                 child: AgentStatusWidget(),
//               ),
              
//               const SizedBox(height: 16),
              
//               // Participant Info (for debugging)
//               Expanded(
//                 flex: 1,
//                 child: Consumer<RoomContext>(
//                   builder: (context, roomCtx, _) {
//                     if (roomCtx.room.localParticipant == null) {
//                       return const SizedBox.shrink();
//                     }
//                     return ParticipantWidget(
//                       participant: roomCtx.room.localParticipant!,
//                       onTrackSubscribed: (track) {
//                         debugPrint('Track subscribed: ${track.kind}');
//                       },
//                     );
//                   },
//                 ),
//               ),
              
//               const SizedBox(height: 16),
              
//               // Control Bar
//               const ControlBar(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//main.dart
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:livekit_components/livekit_components.dart'
    show RoomContext, TranscriptionBuilder;
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'widgets/participant_widget.dart';
import 'widgets/control_bar.dart';
import 'services/token_service.dart';
import 'widgets/agent_status.dart';
import 'widgets/transcription_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Request permissions on startup
  await Permission.microphone.request();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice Assistant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Old theme (commented out)
        // colorScheme: const ColorScheme.dark(
        //   primary: Color(0xFF00D4FF),
        //   secondary: Color(0xFF00A8CC),
        //   surface: Color(0xFF0A0A0A),
        //   onPrimary: Color(0xFF000000),
        //   onSecondary: Color(0xFF000000),
        //   onSurface: Color(0xFFFFFFFF),
        //   tertiary: Color(0xFF1A1A1A),
        // ),
        // scaffoldBackgroundColor: Colors.black,
        // appBarTheme: const AppBarTheme(
        //   backgroundColor: Colors.black,
        //   elevation: 0,
        //   titleTextStyle: TextStyle(
        //     color: Colors.white,
        //     fontSize: 20,
        //     fontWeight: FontWeight.w300,
        //   ),
        // ),
        
        // New yellow theme
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFFD700), // Gold/Yellow
          secondary: Color(0xFFFFC107), // Amber
          surface: Color(0xFF0A0A0A),
          onPrimary: Color(0xFF000000),
          onSecondary: Color(0xFF000000),
          onSurface: Color(0xFFFFFFFF),
          tertiary: Color(0xFF1A1A1A),
        ),
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w300,
          ),
        ),
        useMaterial3: true,
      ),
      home: const VoiceAssistant(),
    );
  }
}

class VoiceAssistant extends StatefulWidget {
  const VoiceAssistant({super.key});
  
  @override
  State<VoiceAssistant> createState() => _VoiceAssistantState();
}

class _VoiceAssistantState extends State<VoiceAssistant> {
  final room = Room(roomOptions: const RoomOptions(enableVisualizer: true));

  @override
  void dispose() {
    room.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => TokenService()),
        ChangeNotifierProvider(create: (context) => RoomContext(room: room)),
      ],
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 2.0,
                colors: [
                  Color(0xFF001122),
                  Color(0xFF000000),
                ],
              ),
            ),
            child: Column(
              children: [
                // Minimal Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Row(
                    children: [
                      // Container(
                      //   width: 8,
                      //   height: 8,
                      //   decoration: BoxDecoration(
                      //     color: Theme.of(context).colorScheme.primary,
                      //     shape: BoxShape.circle,
                      //     boxShadow: [
                      //       BoxShadow(
                      //         color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                      //         blurRadius: 8,
                      //         spreadRadius: 2,
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      // const SizedBox(width: 12),
                      Text(
                        'ACMEVOICE: Acmetyres Assistant',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 16,
                          fontWeight: FontWeight.w300,
                          letterSpacing: 2,
                        ),
                      ),
                      const Spacer(),
                      // Minimal Connection Status
                      // Consumer<RoomContext>(
                      //   builder: (context, roomCtx, _) {
                      //     final isConnected = roomCtx.room.connectionState == 
                      //         ConnectionState.connected;
                      //     return Container(
                      //       width: 8,
                      //       height: 8,
                      //       decoration: BoxDecoration(
                      //         color: isConnected 
                      //             ? const Color(0xFF00FF88)
                      //             : const Color(0xFF666666),
                      //         shape: BoxShape.circle,
                      //         boxShadow: isConnected ? [
                      //           const BoxShadow(
                      //             color: Color(0xFF00FF88),
                      //             blurRadius: 6,
                      //             spreadRadius: 1,
                      //           ),
                      //         ] : null,
                      //       ),
                      //     );
                      //   },
                      // ),
                    ],
                  ),
                ),
                
                // Main Content Area
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        // Minimal Agent Status
                        
                        const AgentStatusWidget(),
                        
                        const SizedBox(height: 20),
                        
                        // Main Transcription Area - Primary Focus
                        Consumer<RoomContext>(
                            builder: (context, roomCtx, _) {
                              final isConnected = roomCtx.room.connectionState == 
                                  ConnectionState.connected;
                              
                              if (!isConnected) {
                                return const SizedBox.shrink();
                              }
                              
                              return
                               Expanded(
                          child:
                              
                               Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0A0A0A),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF1A1A1A),
                                    width: 1,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: TranscriptionBuilder(
                                    builder: (context, transcriptions) {
                                      return TranscriptionWidget(
                                        textColor: Colors.white.withOpacity(0.9),
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withOpacity(0.1),
                                        transcriptions: transcriptions,
                                      );
                                    },
                                  ),
                                ),
                                ) );
                            },
                          ),
                        
                        
                        const SizedBox(height: 32),
                        
                        // Control Bar
                        const ControlBar(),
                        
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}