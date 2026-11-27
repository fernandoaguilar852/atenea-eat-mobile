import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../providers/dashboard_provider.dart';
import '../../../../shared/providers/navigation_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final currencyFormat = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    // Cargar estadísticas al iniciar
    Future.microtask(() => ref.read(dashboardProvider.notifier).loadEstadisticas());
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);

    return Container(
      color: Colors.black,
      child: RefreshIndicator(
        onRefresh: _refreshData,
        child: dashboardState.isLoading && dashboardState.estadisticas == null
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF0d6efd),
                ),
              )
            : dashboardState.error != null && dashboardState.estadisticas == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64.sp,
                          color: const Color(0xFFdc3545),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Error al cargar estadísticas',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          dashboardState.error!,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: const Color(0xFF808080),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 24.h),
                        ElevatedButton(
                          onPressed: () {
                            ref.read(dashboardProvider.notifier).loadEstadisticas();
                          },
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Saludo
                        _buildGreeting(),
                        SizedBox(height: 24.h),

                        // Tarjetas de estadísticas
                        _buildStatsGrid(dashboardState.estadisticas),
                        SizedBox(height: 24.h),

                        // Accesos rápidos
                        _buildQuickActions(),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildGreeting() {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Buenos días';
    } else if (hour < 18) {
      greeting = 'Buenas tardes';
    } else {
      greeting = 'Buenas noches';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          'Resumen de operaciones del día',
          style: TextStyle(
            fontSize: 14.sp,
            color: const Color(0xFFB0B0B0),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(estadisticas) {
    // Si no hay datos, mostrar valores por defecto
    if (estadisticas == null) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 1.5,
        children: [
          _StatCard(
            title: 'Mesas',
            value: '--',
            subtitle: 'Cargando...',
            icon: Icons.table_restaurant,
            color: const Color(0xFF0d6efd),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                ref.read(mainScreenIndexProvider.notifier).state = 0;
              },
              borderRadius: BorderRadius.circular(16.r),
              splashColor: const Color(0xFF198754).withValues(alpha: 0.2),
              highlightColor: const Color(0xFF198754).withValues(alpha: 0.1),
              child: _StatCard(
                title: 'Facturación',
                value: '--',
                subtitle: 'Cargando...',
                icon: Icons.payments,
                color: const Color(0xFF198754),
              ),
            ),
          ),
          _StatCard(
            title: 'Reservas',
            value: '--',
            subtitle: 'Cargando...',
            icon: Icons.event_available,
            color: const Color(0xFF17a2b8),
          ),
          _StatCard(
            title: 'Órdenes',
            value: '--',
            subtitle: 'Cargando...',
            icon: Icons.restaurant_menu,
            color: const Color(0xFF6610f2),
          ),
          _StatCard(
            title: 'Cocina',
            value: '--',
            subtitle: 'Cargando...',
            icon: Icons.restaurant,
            color: const Color(0xFFffc107),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                ref.read(mainScreenIndexProvider.notifier).state = 5;
              },
              borderRadius: BorderRadius.circular(16.r),
              splashColor: const Color(0xFFdc3545).withValues(alpha: 0.2),
              highlightColor: const Color(0xFFdc3545).withValues(alpha: 0.1),
              child: _StatCard(
                title: 'Alertas',
                value: '--',
                subtitle: 'Cargando...',
                icon: Icons.notifications_active,
                color: const Color(0xFFdc3545),
              ),
            ),
          ),
        ],
      );
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12.w,
      mainAxisSpacing: 12.h,
      childAspectRatio: 1.5,
      children: [
        _StatCard(
          title: 'Mesas',
          value: '${estadisticas.totalMesasOcupadas}',
          subtitle: 'de ${estadisticas.totalMesas} ocupadas',
          icon: Icons.table_restaurant,
          color: const Color(0xFF0d6efd),
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              ref.read(mainScreenIndexProvider.notifier).state = 0;
            },
            borderRadius: BorderRadius.circular(16.r),
            splashColor: const Color(0xFF198754).withValues(alpha: 0.2),
            highlightColor: const Color(0xFF198754).withValues(alpha: 0.1),
            child: _StatCard(
              title: 'Facturación',
              value: currencyFormat.format(estadisticas.totalIngresos),
              subtitle: '${estadisticas.cantidadFacturas} facturas',
              icon: Icons.payments,
              color: const Color(0xFF198754),
            ),
          ),
        ),
        _StatCard(
          title: 'Reservas',
          value: '${estadisticas.totalReservasConfirmadas}',
          subtitle: 'de ${estadisticas.totalReservas} totales',
          icon: Icons.event_available,
          color: const Color(0xFF17a2b8),
        ),
        _StatCard(
          title: 'Órdenes',
          value: '${estadisticas.totalOrdenesAbiertas}',
          subtitle: '${estadisticas.totalOrdenesEnProceso} en proceso',
          icon: Icons.restaurant_menu,
          color: const Color(0xFF6610f2),
        ),
        _StatCard(
          title: 'Cocina',
          value: '${estadisticas.totalComandasPendientes}',
          subtitle: 'Pendientes',
          icon: Icons.restaurant,
          color: const Color(0xFFffc107),
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              ref.read(mainScreenIndexProvider.notifier).state = 5;
            },
            borderRadius: BorderRadius.circular(16.r),
            splashColor: const Color(0xFFdc3545).withValues(alpha: 0.2),
            highlightColor: const Color(0xFFdc3545).withValues(alpha: 0.1),
            child: _StatCard(
              title: 'Alertas',
              value: '${estadisticas.cantidadAlertas}',
              subtitle: estadisticas.cantidadAlertas > 0 ? 'Requieren atención' : 'Todo bien',
              icon: Icons.notifications_active,
              color: const Color(0xFFdc3545),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Accesos Rápidos',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                title: 'Productos',
                icon: Icons.inventory_2_outlined,
                color: const Color(0xFF198754),
                // Cambiar al index 8 (ProductosScreen) en el MainScreen
                onTap: () => ref.read(mainScreenIndexProvider.notifier).state = 8,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _QuickAction(
                title: 'Insumos',
                icon: Icons.kitchen_outlined,
                color: const Color(0xFFffc107),
                // Cambiar al index 7 (InsumosScreen) en el MainScreen
                onTap: () => ref.read(mainScreenIndexProvider.notifier).state = 7,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _QuickAction(
                title: 'Reportes',
                icon: Icons.bar_chart,
                color: const Color(0xFF0d6efd),
                // Cambiar al index 3 (ReportesScreen) en el MainScreen
                onTap: () => ref.read(mainScreenIndexProvider.notifier).state = 3,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _refreshData() async {
    await ref.read(dashboardProvider.notifier).refresh();
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFF363636),
          width: 1,
        ),
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFB0B0B0),
                ),
              ),
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  icon,
                  size: 24.sp,
                  color: color,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 2.h),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: const Color(0xFF808080),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        splashColor: color.withValues(alpha: 0.2),
        highlightColor: color.withValues(alpha: 0.1),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
          decoration: BoxDecoration(
            color: const Color(0xFF1a1a1a),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: const Color(0xFF363636),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 26.sp,
                  color: color,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

