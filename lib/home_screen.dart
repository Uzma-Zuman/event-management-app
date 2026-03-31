import 'package:event_management_app/setting_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'event_screen.dart';
import 'package:table_calendar/table_calendar.dart';

class HomeScreen extends StatefulWidget {
  final Function(bool)? onThemeChanged;

  const HomeScreen({super.key, this.onThemeChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, String>> events = [];

  Map<String, int> getEventStats() {
    final Map<String, int> stats = {};
    for (var event in events) {
      if (event['date'] != null && event['date']!.isNotEmpty) {
        final dt = DateFormat('dd MMM yyyy').parse(event['date']!);
        final month = DateFormat('MMM').format(dt);
        stats[month] = (stats[month] ?? 0) + 1;
      }
    }
    return stats;
  }

  @override
  Widget build(BuildContext context) {
    final stats = getEventStats();
    final total = events.length;
    final completed = 0;
    final upcoming = total;
    final progress = total == 0 ? 0.0 : upcoming / total;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
        backgroundColor: theme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final newEvent = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEventScreen()),
          );
          if (newEvent != null) {
            setState(() => events.add(newEvent));
          }
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            const SizedBox(height: 20),
            _modernDashboard(total, upcoming, completed, progress, stats, theme),
            const SizedBox(height: 12),
            Expanded(
              child: events.isEmpty
                  ? _emptyState(theme)
                  : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: events.length,
                itemBuilder: (_, i) => _eventCard(events[i], theme),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _header() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Row(
        children: [
          const Text(
            "My Events",
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.calendar_month, color: Colors.white, size: 26),
            onPressed: () {
              // Open modern calendar in bottom sheet
              showModalBottomSheet(
                context: context,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                backgroundColor: Colors.white,
                builder: (context) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: TableCalendar(
                      firstDay: DateTime(2000),
                      lastDay: DateTime(2100),
                      focusedDay: DateTime.now(),
                      calendarStyle: CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: const Color(0xFF2575FC),
                          shape: BoxShape.circle,
                        ),
                        selectedDecoration: BoxDecoration(
                          color: const Color(0xFF6A11CB),
                          shape: BoxShape.circle,
                        ),
                        weekendTextStyle: const TextStyle(color: Colors.redAccent),
                        defaultTextStyle: const TextStyle(color: Colors.black87),
                      ),
                      headerStyle: HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                        titleTextStyle: const TextStyle(
                          color: Color(0xFF6A11CB),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        leftChevronIcon: const Icon(Icons.chevron_left, color: Color(0xFF6A11CB)),
                        rightChevronIcon: const Icon(Icons.chevron_right, color: Color(0xFF6A11CB)),
                      ),
                      onDaySelected: (selectedDay, focusedDay) {
                        print("Selected day: $selectedDay");
                        Navigator.pop(context); // close bottom sheet after selecting
                      },
                    ),
                  );
                },
              );
            },
          ),

          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white, size: 26),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(
                    onThemeChanged: (value) {
                      widget.onThemeChanged?.call(value);
                    },
                    onResetEvents: () {
                      setState(() {
                        events.clear();
                      });
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ================= MODERN DASHBOARD =================
  Widget _modernDashboard(
      int total,
      int upcoming,
      int completed,
      double progress,
      Map<String, int> stats,
      ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          /// KPIs + Chart Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // LEFT: KPIs
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _dashboardKpi("Total", total, Colors.orange),
                    const SizedBox(height: 12),
                    _dashboardKpi("Upcoming", upcoming, Colors.green),
                    const SizedBox(height: 12),
                    _dashboardKpi("Completed", completed, Colors.blueAccent),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // RIGHT: Chart
              Expanded(
                child: Container(
                  height: 120,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: stats.isEmpty
                      ? const Center(
                    child: Text("No data", style: TextStyle(color: Colors.white70)),
                  )
                      : BarChart(
                    BarChartData(
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final i = value.toInt();
                              if (i < stats.keys.length) {
                                return Text(stats.keys.elementAt(i),
                                    style: const TextStyle(color: Colors.white, fontSize: 12));
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                      barGroups: List.generate(stats.length, (i) {
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: stats.values.elementAt(i).toDouble(),
                              width: 14,
                              borderRadius: BorderRadius.circular(6),
                              color: Colors.white,
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          /// PROGRESS BAR
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text("${(progress * 100).toInt()}%",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dashboardKpi(String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white70)),
          const Spacer(),
          Text(value.toString(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
  Widget _eventCard(Map<String, String> event, ThemeData theme) {
    return InkWell(
      onTap: () {
        // Optional: navigate to event details
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: theme.brightness == Brightness.dark
                  ? Colors.black.withOpacity(0.4)
                  : Colors.grey.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Gradient icon circle
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [theme.primaryColor.withOpacity(0.8), theme.primaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: theme.primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.event, color: Colors.white),
            ),
            const SizedBox(width: 12),
            // Event Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + PopupMenuButton Row
                  // Title + PopupMenuButton Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 14), // keeps title position same
                          child: Text(
                            event['title'] ?? 'Untitled Event',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: theme.textTheme.bodyLarge?.color,
                            ),
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            _editEvent(event);
                          } else if (value == 'delete') {
                            _deleteEvent(event);
                          }
                        },
                        icon: Icon(Icons.more_vert, color: theme.textTheme.bodyMedium?.color),
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'edit', child: Text('Edit')),
                          const PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 1), // **Even smaller space**
// Date & Location Row
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        event['date'] ?? '',
                        style: TextStyle(
                          fontSize: 13,
                          color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.location_on, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event['location'] ?? '',
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if ((event['description'] ?? '').isNotEmpty) ...[
                    const SizedBox(height: 2), // Slightly reduced space
                    Text(
                      event['description']!,
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editEvent(Map<String, String> event) async {
    final editedEvent = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEventScreen(event: event), // pass existing event data
      ),
    );

    if (editedEvent != null) {
      setState(() {
        final index = events.indexOf(event);
        events[index] = Map<String, String>.from(editedEvent);
      });
    }
  }

// Example delete function
  void _deleteEvent(Map<String, String> event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Event'),
        content: const Text('Are you sure you want to delete this event?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => events.remove(event));
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }


  Widget _emptyState(ThemeData theme) {
    return Center(
      child: Text("No events added yet",
          style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.7))),
    );
  }
}
