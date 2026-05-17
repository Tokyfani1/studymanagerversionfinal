import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../providers/subject_provider.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/alarm_service.dart';
import '../../core/services/alarm_service.dart';
class PlannerScreen extends ConsumerStatefulWidget {
  const PlannerScreen({super.key});

  @override
  ConsumerState<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends ConsumerState<PlannerScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String _filter = 'all'; // 'all', 'completed', 'pending'
  TaskPriority? _priorityFilter;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    NotificationService.initialize();
    NotificationService.requestPermission();
  }

  @override
  Widget build(BuildContext context) {
    final allTasks = ref.watch(taskProvider);
    final subjects = ref.watch(subjectProvider);
    
    // Filtrer les tâches pour le jour sélectionné
    final selectedDayTasks = _selectedDay != null
        ? allTasks.where((task) =>
            task.dueDate.year == _selectedDay!.year &&
            task.dueDate.month == _selectedDay!.month &&
            task.dueDate.day == _selectedDay!.day)
        .toList()
        : [];

    // Appliquer les filtres
    var filteredTasks = selectedDayTasks;
    if (_filter == 'completed') {
      filteredTasks = filteredTasks.where((t) => t.isCompleted).toList();
    } else if (_filter == 'pending') {
      filteredTasks = filteredTasks.where((t) => !t.isCompleted).toList();
    }
    if (_priorityFilter != null) {
      filteredTasks = filteredTasks.where((t) => t.priority == _priorityFilter).toList();
    }

    // Trier par priorité puis par heure
    filteredTasks.sort((a, b) {
      final priorityCompare = b.priority.index.compareTo(a.priority.index);
      if (priorityCompare != 0) return priorityCompare;
      if (a.dueTime == null && b.dueTime == null) return 0;
      if (a.dueTime == null) return 1;
      if (b.dueTime == null) return -1;
      return a.dueTime!.hour * 60 + a.dueTime!.minute
          .compareTo(b.dueTime!.hour * 60 + b.dueTime!.minute);
    });

    // Compter les tâches par jour pour le calendrier
    final eventsByDay = <DateTime, List<Task>>{};
    for (var task in allTasks) {
      final day = DateTime(task.dueDate.year, task.dueDate.month, task.dueDate.day);
      eventsByDay.putIfAbsent(day, () => []).add(task);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Calendrier
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TableCalendar(
                firstDay: DateTime.utc(2024, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) {
                  return isSameDay(_selectedDay, day);
                },
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (format) {
                  setState(() => _calendarFormat = format);
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: BoxDecoration(
                    color: AppTheme.accentColor,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: HeaderStyle(
                  formatButtonVisible: true,
                  titleCentered: true,
                  formatButtonDecoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                eventLoader: (day) {
                  return eventsByDay[day] ?? [];
                },
                calendarBuilders: CalendarBuilders(
                  markerBuilder: (context, date, events) {
                    if (events.isEmpty) return null;
                    return Positioned(
                      bottom: 1,
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppTheme.accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Filtres
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _buildFilterChip('Toutes', 'all'),
                  const SizedBox(width: 8),
                  _buildFilterChip('À faire', 'pending'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Terminées', 'completed'),
                  const Spacer(),
                  _buildPriorityFilter(),
                ],
              ),
            ),

            // En-tête du jour sélectionné
            if (_selectedDay != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('EEEE d MMMM', 'fr_FR').format(_selectedDay!),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add, color: Colors.white, size: 20),
                        onPressed: () => _showAddTaskDialog(subjects),
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Liste des tâches
            Expanded(
              child: filteredTasks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.task_alt, size: 64, color: Colors.grey.shade300),
                          const SizedBox(height: 12),
                          Text(
                            'Aucune tâche',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Appuyez sur + pour ajouter une tâche',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredTasks.length,
                      itemBuilder: (context, index) {
                        return _buildTaskCard(filteredTasks[index], subjects);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String filter) {
    final isSelected = _filter == filter;
    return GestureDetector(
      onTap: () => setState(() => _filter = filter),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityFilter() {
    return PopupMenuButton<TaskPriority?>(
      icon: Icon(
        Icons.filter_list,
        color: _priorityFilter != null ? AppTheme.primaryColor : Colors.grey,
      ),
      tooltip: 'Filtrer par priorité',
      onSelected: (priority) {
        setState(() => _priorityFilter = priority);
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: null,
          child: Text('Toutes les priorités'),
        ),
        ...TaskPriority.values.map((priority) => PopupMenuItem(
          value: priority,
          child: Row(
            children: [
              Icon(priority.icon, color: priority.color, size: 20),
              const SizedBox(width: 8),
              Text(priority.label),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildTaskCard(Task task, List subjects) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showEditTaskDialog(task, subjects),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Checkbox
              GestureDetector(
                onTap: () {
                  ref.read(taskProvider.notifier).toggleTaskCompletion(task.id);
                  if (task.isCompleted) {
                    NotificationService.cancelNotification(task.id.hashCode);
                  }
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: task.isCompleted
                          ? AppTheme.secondaryColor
                          : task.priority.color,
                      width: 2,
                    ),
                    color: task.isCompleted
                        ? AppTheme.secondaryColor
                        : Colors.transparent,
                  ),
                  child: task.isCompleted
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              
              // Contenu
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    if (task.subject != null || task.dueTime != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            if (task.subject != null) ...[
                              Icon(Icons.book, size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Text(
                                task.subject!,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 12),
                            ],
                            if (task.dueTime != null) ...[
                              Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Text(
                                task.dueTime!.format(context),
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              
              // Priorité
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: task.priority.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(task.priority.icon, size: 14, color: task.priority.color),
                    const SizedBox(width: 4),
                    Text(
                      task.priority.label,
                      style: TextStyle(
                        color: task.priority.color,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn().slideX();
  }

  void _showAddTaskDialog(List subjects) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    String? selectedSubject;
    TimeOfDay? selectedTime;
    TaskPriority selectedPriority = TaskPriority.medium;
    DateTime selectedDate = _selectedDay ?? DateTime.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nouvelle tâche'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Titre',
                    hintText: 'Ex: Réviser le chapitre 3',
                    prefixIcon: Icon(Icons.task),
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description (optionnel)',
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                
                // Sélection matière
                DropdownButtonFormField<String>(
                  value: selectedSubject,
                  decoration: const InputDecoration(
                    labelText: 'Matière',
                    prefixIcon: Icon(Icons.book),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Sans matière'),
                    ),
                    if (subjects.isNotEmpty)
                      ...subjects.map<DropdownMenuItem<String>>((s) => DropdownMenuItem(
                        value: s.name,
                        child: Text(s.name),
                      )),
                  ],
                  onChanged: (val) => setDialogState(() => selectedSubject = val),
                ),
                const SizedBox(height: 12),
                
                // Sélection date
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Date'),
                  subtitle: Text(DateFormat('d MMM yyyy', 'fr_FR').format(selectedDate)),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setDialogState(() => selectedDate = date);
                    }
                  },
                ),
                
                // Sélection heure
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.access_time),
                  title: const Text('Heure'),
                  subtitle: Text(
                    selectedTime != null
                        ? selectedTime!.format(context)
                        : 'Non définie',
                  ),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (time != null) {
                      setDialogState(() => selectedTime = time);
                    }
                  },
                ),
                const SizedBox(height: 12),
                
                // Priorité
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Priorité', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: TaskPriority.values.map((priority) {
                        final isSelected = selectedPriority == priority;
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedPriority = priority),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? priority.color.withOpacity(0.2)
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected ? priority.color : Colors.transparent,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(priority.icon, size: 16, color: priority.color),
                                const SizedBox(width: 4),
                                Text(
                                  priority.label,
                                  style: TextStyle(
                                    color: priority.color,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  final task = Task(
                    id: const Uuid().v4(),
                    title: titleController.text,
                    description: descriptionController.text,
                    subject: selectedSubject,
                    dueDate: selectedDate,
                    dueTime: selectedTime,
                    priority: selectedPriority,
                    estimatedMinutes: 30,
                  );
                  
                  ref.read(taskProvider.notifier).addTask(task);
                  
                  // Programmer notification si l'heure est définie
                  
                  // Dans _showAddTaskDialog, remplacer la notification par :
                  

                  // Dans _showAddTaskDialog :
                  if (selectedTime != null) {
                    AlarmService.scheduleAlarm(
                      taskId: task.id.hashCode.abs(),
                      title: task.title,
                      subject: task.subject ?? 'Général',
                      hour: selectedTime!.hour,
                      minute: selectedTime!.minute,
                      day: selectedDate.day,
                      month: selectedDate.month,
                      year: selectedDate.year,
                    );
                  }
                                    
                  Navigator.pop(context);
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditTaskDialog(Task task, List subjects) {
    final titleController = TextEditingController(text: task.title);
    final descriptionController = TextEditingController(text: task.description ?? '');
    String? selectedSubject = task.subject;
    TimeOfDay? selectedTime = task.dueTime;
    TaskPriority selectedPriority = task.priority;
    DateTime selectedDate = task.dueDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Modifier la tâche'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Titre'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedSubject,
                  decoration: const InputDecoration(labelText: 'Matière'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Sans matière')),
                    if (subjects.isNotEmpty)
                      ...subjects.map<DropdownMenuItem<String>>((s) => DropdownMenuItem(
                        value: s.name,
                        child: Text(s.name),
                      )),
                  ],
                  onChanged: (val) => setDialogState(() => selectedSubject = val),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Date'),
                  subtitle: Text(DateFormat('d MMM yyyy', 'fr_FR').format(selectedDate)),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) setDialogState(() => selectedDate = date);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.access_time),
                  title: const Text('Heure'),
                  subtitle: Text(selectedTime?.format(context) ?? 'Non définie'),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: selectedTime ?? TimeOfDay.now(),
                    );
                    if (time != null) setDialogState(() => selectedTime = time);
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: TaskPriority.values.map((priority) {
                    final isSelected = selectedPriority == priority;
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedPriority = priority),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? priority.color.withOpacity(0.2) : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isSelected ? priority.color : Colors.transparent),
                        ),
                        child: Text(priority.label, style: TextStyle(color: priority.color, fontSize: 12)),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                ref.read(taskProvider.notifier).deleteTask(task.id);
                NotificationService.cancelNotification(task.id.hashCode);
                Navigator.pop(context);
              },
              child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                task.title = titleController.text;
                task.description = descriptionController.text;
                task.subject = selectedSubject;
                task.dueDate = selectedDate;
                task.dueTime = selectedTime;
                task.priority = selectedPriority;
                ref.read(taskProvider.notifier).updateTask(task);
                
                // Mettre à jour la notification
                NotificationService.cancelNotification(task.id.hashCode);
                if (selectedTime != null) {
                  final scheduledDate = DateTime(
                    selectedDate.year, selectedDate.month, selectedDate.day,
                    selectedTime!.hour, selectedTime!.minute,
                  );
                  if (scheduledDate.isAfter(DateTime.now())) {
                    NotificationService.showTaskReminder(
                      id: task.id.hashCode,
                      taskTitle: task.title,
                      subject: task.subject ?? 'Général',
                      scheduledDate: scheduledDate,
                    );
                  }
                }
                
                Navigator.pop(context);
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}