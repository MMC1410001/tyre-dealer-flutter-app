//agent_status.dart
import 'package:flutter/material.dart';
import 'package:livekit_components/livekit_components.dart';
import 'package:provider/provider.dart';

enum AgentState {
  initializing,
  speaking,
  thinking,
  listening;

  static AgentState fromString(String value) {
    return AgentState.values.firstWhere(
      (state) => state.name == value,
      orElse: () => AgentState.initializing,
    );
  }
}

class AgentStatusWidget extends StatefulWidget {
  const AgentStatusWidget({super.key});

  @override
  State<AgentStatusWidget> createState() => _AgentStatusWidgetState();
}

class _AgentStatusWidgetState extends State<AgentStatusWidget> {
  @override
  Widget build(BuildContext context) {
    return Consumer<RoomContext>(
      builder: (context, roomContext, _) {
        // Check if any agent is connected
        final agentParticipants = roomContext.room.remoteParticipants.values
            .where((p) => p.identity.startsWith('agent-'))
            .toList();

        final isAgentConnected = agentParticipants.isNotEmpty;

        // Minimal horizontal status bar

        return isAgentConnected
            ? Container(
                height: 60,
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0A0A),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: isAgentConnected
                        ? const Color(0xFF00FF88).withOpacity(0.3)
                        : const Color(0xFF666666).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    // Status indicator
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isAgentConnected
                            ? const Color(0xFF00FF88)
                            : const Color(0xFF666666),
                        shape: BoxShape.circle,
                        boxShadow: isAgentConnected
                            ? [
                                const BoxShadow(
                                  color: Color(0xFF00FF88),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Status text
                    Expanded(
                      child: Text(
                        isAgentConnected ? 'Assistant Active' : 'Connecting...',
                        style: TextStyle(
                          color: isAgentConnected
                              ? Colors.white.withOpacity(0.9)
                              : Colors.white.withOpacity(0.6),
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),

                    // Audio visualizer when connected
                    if (isAgentConnected)
                      ParticipantSelector(
                        filter: (identifier) =>
                            identifier.isAudio && !identifier.isLocal,
                        builder: (context, identifier) {
                          return SizedBox(
                            width: 60,
                            height: 24,
                            child: AudioVisualizerWidget(
                              options: const AudioVisualizerWidgetOptions(
                                width: 3,
                                spacing: 2,
                                minHeight: 4,
                                maxHeight: 20,
                                color: Color(0xFF00FF88),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              )
            : const SizedBox();
      },
    );
  }
}
