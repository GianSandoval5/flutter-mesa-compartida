import 'package:material_ui/material_ui.dart';
import '../domain/models.dart';
import 'gathering_store.dart';

const ink = Color(0xFF20312D);
const green = Color(0xFF2E6F62);
const clay = Color(0xFFC76B4F);
const cream = Color(0xFFFFF8EC);
const pale = Color(0xFFE4F0EA);

class SharedTableApp extends StatefulWidget {
  const SharedTableApp(
      {super.key, required this.store, required this.endpoint});
  final GatheringStore store;
  final String endpoint;
  @override
  State<SharedTableApp> createState() => _SharedTableAppState();
}

class _SharedTableAppState extends State<SharedTableApp> {
  @override
  void initState() {
    super.initState();
    widget.store.addListener(_changed);
    widget.store.refresh();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.store.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mesa Compartida',
      theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: green, surface: cream),
          scaffoldBackgroundColor: cream,
          cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
          inputDecorationTheme:
              const InputDecorationTheme(border: OutlineInputBorder())),
      home: HomeScreen(store: widget.store, endpoint: widget.endpoint));
}

class PageFrame extends StatelessWidget {
  const PageFrame(
      {super.key, required this.title, required this.child, this.action});
  final String title;
  final Widget child;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          actions: action == null ? null : [action!]),
      body: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760), child: child)));
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.endpoint,
  });

  final GatheringStore store;
  final String endpoint;

  @override
  Widget build(BuildContext context) {
    if (store.loading && store.gatherings.isEmpty) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            semanticsLabel: 'Cargando reuniones',
          ),
        ),
      );
    }
    if (store.error != null && store.gatherings.isEmpty) {
      return Scaffold(
        body: EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'MobileLab no está disponible',
          body: '${store.error}\n$endpoint',
          action: FilledButton(
            onPressed: store.refresh,
            child: const Text('Reintentar'),
          ),
        ),
      );
    }

    final open = store.gatherings
        .where((item) => item.status != GatheringStatus.closed)
        .length;
    final ordered = [...store.gatherings]
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

    return PageFrame(
      title: 'Mesa Compartida',
      action: IconButton(
        tooltip: 'Ver resumen',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SummaryScreen(store: store)),
        ),
        icon: const Icon(Icons.insights_outlined),
      ),
      child: RefreshIndicator(
        onRefresh: store.refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: green,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'COORDINAR SIN REPETIR',
                    style: TextStyle(
                      color: Color(0xFFCFE5DC),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    '$open mesas activas',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Platos, responsables y llegadas en un solo lugar.',
                    style: TextStyle(color: Color(0xFFE5F0EC)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (store.gatherings.isEmpty)
              EmptyState(
                icon: Icons.table_restaurant_outlined,
                title: 'Tu primera mesa empieza aquí',
                body:
                    'Crea una reunión con datos de demostración y reparte los aportes.',
                action: FilledButton(
                  onPressed: () => _newEvent(context),
                  child: const Text('Crear reunión'),
                ),
              )
            else
              ...ordered.map(
                (event) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: EventCard(
                    event: event,
                    dishes: store.forEvent(event.id),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EventDetailScreen(
                          store: store,
                          eventId: event.id,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => _newEvent(context),
              icon: const Icon(Icons.add),
              label: const Text('Nueva reunión'),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Datos sintéticos · MobileLab local · sin cuentas',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _newEvent(BuildContext context) => Navigator.push(context,
      MaterialPageRoute(builder: (_) => GatheringFormScreen(store: store)));
}

class EventCard extends StatelessWidget {
  const EventCard(
      {super.key,
      required this.event,
      required this.dishes,
      required this.onTap});
  final Gathering event;
  final List<DishCommitment> dishes;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final coverage = coverageFor(event, dishes);
    return Semantics(
      button: true,
      label:
          '${event.title}, ${gatheringStatusLabel(event.status)}, ${dishes.length} aportes',
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(19),
            side: const BorderSide(color: Color(0xFFD5E0DA))),
        child: InkWell(
          borderRadius: BorderRadius.circular(19),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(event.title,
                        style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: ink))),
                StatusPill(gatheringStatusLabel(event.status))
              ]),
              const SizedBox(height: 8),
              Text('${event.place} · ${event.guests} personas',
                  style: const TextStyle(
                      color: green, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                  value: coverage.clamp(0, 1),
                  semanticsLabel: 'Cobertura de porciones',
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8)),
              const SizedBox(height: 6),
              Text('${totalServings(dishes)} porciones comprometidas',
                  style: const TextStyle(color: Colors.black54)),
            ]),
          ),
        ),
      ),
    );
  }
}

class GatheringFormScreen extends StatefulWidget {
  const GatheringFormScreen({super.key, required this.store});
  final GatheringStore store;
  @override
  State<GatheringFormScreen> createState() => _GatheringFormScreenState();
}

class _GatheringFormScreenState extends State<GatheringFormScreen> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController();
  final place = TextEditingController();
  final guests = TextEditingController(text: '8');
  final note = TextEditingController();
  @override
  void dispose() {
    title.dispose();
    place.dispose();
    guests.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageFrame(
      title: 'Nueva reunión',
      child: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            const Text('Prepara una mesa equilibrada',
                style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 6),
            const Text(
                'Usa nombres simples. Las semillas y ejemplos son sintéticos.'),
            const SizedBox(height: 20),
            TextFormField(
                controller: title,
                decoration:
                    const InputDecoration(labelText: 'Nombre de la reunión'),
                validator: (v) => (v?.trim().length ?? 0) < 3
                    ? 'Escribe al menos 3 caracteres.'
                    : null),
            const SizedBox(height: 14),
            TextFormField(
                controller: place,
                decoration: const InputDecoration(labelText: 'Lugar'),
                validator: (v) =>
                    (v?.trim().length ?? 0) < 2 ? 'Indica un lugar.' : null),
            const SizedBox(height: 14),
            TextFormField(
                controller: guests,
                decoration: const InputDecoration(labelText: 'Personas'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return n == null || n < 2 || n > 200
                      ? 'Usa un número entre 2 y 200.'
                      : null;
                }),
            const SizedBox(height: 14),
            TextFormField(
                controller: note,
                decoration: const InputDecoration(labelText: 'Nota opcional'),
                maxLines: 3),
            const SizedBox(height: 18),
            FilledButton(
                key: const Key('save-gathering'),
                onPressed: _save,
                child: const Text('Guardar reunión'))
          ])));
  Future<void> _save() async {
    if (!form.currentState!.validate()) {
      return;
    }
    final now = DateTime.now();
    final value = Gathering(
        id: 'gathering-${now.microsecondsSinceEpoch}',
        title: title.text.trim(),
        place: place.text.trim(),
        startsAt: now.add(const Duration(days: 2)),
        guests: int.parse(guests.text),
        status: GatheringStatus.planning,
        note: note.text.trim());
    if (await widget.store.saveGathering(value) && mounted) {
      Navigator.pop(context);
    }
  }
}

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen(
      {super.key, required this.store, required this.eventId});
  final GatheringStore store;
  final String eventId;
  @override
  Widget build(BuildContext context) {
    final event = store.byId(eventId);
    if (event == null) {
      return const Scaffold(
          body: EmptyState(
              icon: Icons.search_off,
              title: 'Reunión no disponible',
              body: 'Vuelve al inicio.'));
    }
    final dishes = store.forEvent(event.id);
    return PageFrame(
        title: event.title,
        action: IconButton(
            tooltip: 'Ver recepción',
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        ArrivalScreen(store: store, eventId: event.id))),
            icon: const Icon(Icons.door_front_door_outlined)),
        child: ListView(padding: const EdgeInsets.all(18), children: [
          Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                  color: green, borderRadius: BorderRadius.circular(24)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(gatheringStatusLabel(event.status).toUpperCase(),
                        style: const TextStyle(
                            color: Color(0xFFCFE5DC),
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('${event.guests} personas en ${event.place}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Text('${totalServings(dishes)} porciones comprometidas',
                        style: const TextStyle(color: Color(0xFFE5F0EC)))
                  ])),
          const SizedBox(height: 18),
          Row(children: [
            const Expanded(
                child: Text('Aportes',
                    style:
                        TextStyle(fontSize: 21, fontWeight: FontWeight.w900))),
            TextButton.icon(
                onPressed: event.status == GatheringStatus.planning
                    ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => DishFormScreen(
                                store: store, eventId: event.id)))
                    : null,
                icon: const Icon(Icons.add),
                label: const Text('Añadir'))
          ]),
          if (dishes.isEmpty)
            const EmptyState(
                icon: Icons.lunch_dining_outlined,
                title: 'Aún no hay aportes',
                body: 'Añade el primer plato, bebida o insumo.')
          else
            ...dishes.map((dish) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: DishTile(dish: dish))),
          const SizedBox(height: 12),
          if (event.status == GatheringStatus.planning)
            FilledButton(
                onPressed: () => _advance(context, openArrivals(event, dishes)),
                child: const Text('Abrir recepción'))
          else if (event.status == GatheringStatus.arrivals)
            FilledButton(
                onPressed: () =>
                    _advance(context, closeGathering(event, dishes)),
                child: const Text('Cerrar reunión')),
          const SizedBox(height: 8),
          OutlinedButton(
              onPressed: () => _delete(context),
              child: const Text('Eliminar reunión'))
        ]));
  }

  Future<void> _advance(BuildContext context, Gathering next) async {
    try {
      await store.saveGathering(next);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
            context: context,
            builder: (_) => AlertDialog(
                    title: const Text('Eliminar reunión'),
                    content: const Text('Se retirará de la demo local.'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar')),
                      FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Eliminar'))
                    ])) ??
        false;
    if (ok && await store.deleteGathering(eventId) && context.mounted) {
      Navigator.pop(context);
    }
  }
}

class DishFormScreen extends StatefulWidget {
  const DishFormScreen({super.key, required this.store, required this.eventId});
  final GatheringStore store;
  final String eventId;
  @override
  State<DishFormScreen> createState() => _DishFormScreenState();
}

class _DishFormScreenState extends State<DishFormScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final person = TextEditingController();
  final servings = TextEditingController(text: '4');
  final note = TextEditingController();
  DishCategory category = DishCategory.main;
  @override
  void dispose() {
    name.dispose();
    person.dispose();
    servings.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageFrame(
      title: 'Nuevo aporte',
      child: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            const Text('¿Qué llegará a la mesa?',
                style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 18),
            TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Plato o aporte'),
                validator: (v) =>
                    (v?.trim().length ?? 0) < 2 ? 'Describe el aporte.' : null),
            const SizedBox(height: 14),
            TextFormField(
                controller: person,
                decoration: const InputDecoration(labelText: 'Responsable'),
                validator: (v) => (v?.trim().length ?? 0) < 2
                    ? 'Indica un responsable.'
                    : null),
            const SizedBox(height: 14),
            DropdownButtonFormField<DishCategory>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: DishCategory.values
                    .map((item) => DropdownMenuItem(
                        value: item, child: Text(categoryLabel(item))))
                    .toList(),
                onChanged: (value) => setState(() => category = value!)),
            const SizedBox(height: 14),
            TextFormField(
                controller: servings,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Porciones'),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return n == null || n < 1 || n > 200
                      ? 'Usa un número entre 1 y 200.'
                      : null;
                }),
            const SizedBox(height: 14),
            TextFormField(
                controller: note,
                decoration: const InputDecoration(
                    labelText: 'Nota alimentaria opcional',
                    helperText:
                        'Es informativa; confirma ingredientes directamente.'),
                maxLines: 2),
            const SizedBox(height: 18),
            FilledButton(
                key: const Key('save-dish'),
                onPressed: _save,
                child: const Text('Guardar aporte'))
          ])));
  Future<void> _save() async {
    if (!form.currentState!.validate()) {
      return;
    }
    try {
      final value = addDish(
          widget.store.dishes,
          DishCommitment(
              id: 'dish-${DateTime.now().microsecondsSinceEpoch}',
              gatheringId: widget.eventId,
              name: name.text.trim(),
              person: person.text.trim(),
              category: category,
              servings: int.parse(servings.text),
              status: DishStatus.promised,
              dietaryNote: note.text.trim()));
      if (await widget.store.saveDish(value) && mounted) {
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }
}

class ArrivalScreen extends StatelessWidget {
  const ArrivalScreen({super.key, required this.store, required this.eventId});
  final GatheringStore store;
  final String eventId;
  @override
  Widget build(BuildContext context) {
    final dishes = store.forEvent(eventId);
    return PageFrame(
        title: 'Recepción',
        child: ListView(padding: const EdgeInsets.all(18), children: [
          const Text('Confirma lo que está listo y lo que ya llegó.',
              style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 16),
          if (dishes.isEmpty)
            const EmptyState(
                icon: Icons.inbox_outlined,
                title: 'Sin aportes',
                body: 'Vuelve a la reunión y registra uno.')
          else
            ...dishes.map((dish) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                    color: Colors.white,
                    child: ListTile(
                        minTileHeight: 68,
                        leading: CircleAvatar(
                            backgroundColor: dish.status == DishStatus.arrived
                                ? green
                                : pale,
                            child: Icon(
                                dish.status == DishStatus.arrived
                                    ? Icons.check
                                    : Icons.restaurant,
                                color: dish.status == DishStatus.arrived
                                    ? Colors.white
                                    : green)),
                        title: Text(dish.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(
                            '${dish.person} · ${dishStatusLabel(dish.status)}'),
                        trailing: dish.status == DishStatus.arrived
                            ? null
                            : FilledButton.tonal(
                                onPressed: () async {
                                  try {
                                    await store.saveDish(advanceDish(dish));
                                  } catch (error) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(SnackBar(
                                              content: Text(error.toString())));
                                    }
                                  }
                                },
                                child: Text(dish.status == DishStatus.promised
                                    ? 'Listo'
                                    : 'Llegó'))))))
        ]));
  }
}

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.store});
  final GatheringStore store;
  @override
  Widget build(BuildContext context) {
    final arrived =
        store.dishes.where((item) => item.status == DishStatus.arrived).length;
    final servings = totalServings(store.dishes);
    return PageFrame(
        title: 'Resumen',
        child: ListView(padding: const EdgeInsets.all(18), children: [
          Wrap(spacing: 10, runSpacing: 10, children: [
            Metric(value: '${store.gatherings.length}', label: 'reuniones'),
            Metric(value: '${store.dishes.length}', label: 'aportes'),
            Metric(value: '$arrived', label: 'llegaron'),
            Metric(value: '$servings', label: 'porciones')
          ]),
          const SizedBox(height: 20),
          const Text('Categorías',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          ...DishCategory.values.map((category) {
            final count =
                store.dishes.where((item) => item.category == category).length;
            return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(categoryLabel(category)),
                trailing: Text('$count',
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, color: green)));
          }),
          const SizedBox(height: 14),
          const Card(
              color: pale,
              child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text(
                      'Las notas alimentarias son informativas y no garantizan ausencia de alérgenos. Confirma ingredientes y preparación directamente con cada responsable.')))
        ]));
  }
}

class DishTile extends StatelessWidget {
  const DishTile({super.key, required this.dish});
  final DishCommitment dish;
  @override
  Widget build(BuildContext context) => Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Color(0xFFD5E0DA))),
      child: ListTile(
          minTileHeight: 68,
          leading: const CircleAvatar(
              backgroundColor: pale,
              child: Icon(Icons.restaurant, color: green)),
          title: Text(dish.name,
              style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text('${dish.person} · ${dish.servings} porciones'),
          trailing: Text(dishStatusLabel(dish.status),
              style:
                  const TextStyle(color: clay, fontWeight: FontWeight.w800))));
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration:
          BoxDecoration(color: pale, borderRadius: BorderRadius.circular(18)),
      child: Text(label,
          style: const TextStyle(
              color: green, fontWeight: FontWeight.w800, fontSize: 12)));
}

class Metric extends StatelessWidget {
  const Metric({super.key, required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Semantics(
      label: '$value $label',
      child: Container(
          width: 150,
          height: 108,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
              color: green, borderRadius: BorderRadius.circular(18)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900)),
            Text(label, style: const TextStyle(color: Color(0xFFCFE5DC)))
          ])));
}

class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      required this.body,
      this.action});
  final IconData icon;
  final String title;
  final String body;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
      child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 62, color: green),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w900, color: ink)),
            const SizedBox(height: 8),
            Text(body,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, height: 1.4)),
            if (action != null) ...[const SizedBox(height: 18), action!]
          ])));
}
