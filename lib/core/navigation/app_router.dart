import '../../features/authentication/presentation/otp_verification_screen.dart';
import '../../features/business_dashboard/presentation/business_dashboard_screen.dart';
import '../../features/provider_dashboard/presentation/provider_dashboard_screen.dart';
import 'package:go_router/go_router.dart';
import '../../features/tourism/presentation/explore_map_screen.dart';
import '../../features/businesses/presentation/provider_wizard_screen.dart';
import '../../features/fan_preferences/presentation/fan_preferences_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/onboarding/presentation/language_country_screen.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/home/presentation/home_feed_screen.dart';
import '../../features/football/presentation/football_home_screen.dart';
import '../../features/football/presentation/fixtures_screen.dart';
import '../../features/football/presentation/standings_screen.dart';
import '../../features/football/presentation/teams_screen.dart';
import '../../features/football/presentation/match_details_screen.dart';
import '../../features/tourism/presentation/explore_screen.dart';
import '../../features/tourism/presentation/destination_details_screen.dart';
import '../../features/tourism/presentation/saved_places_screen.dart';
import '../../features/tourism/presentation/country_details_screen.dart';
import '../../features/tourism/presentation/tour_guides_screen.dart';
import '../../features/tourism/presentation/guide_profile_screen.dart';
import '../../features/businesses/presentation/business_directory_screen.dart';
import '../../features/businesses/presentation/business_details_screen.dart';
import '../../features/businesses/presentation/my_businesses_screen.dart';
import '../../features/marketplace/presentation/marketplace_home_screen.dart';
import '../../features/marketplace/presentation/product_details_screen.dart';
import '../../features/marketplace/presentation/cart_screen.dart';
import '../../features/marketplace/presentation/checkout_screen.dart';
import '../../features/marketplace/presentation/my_orders_screen.dart';
import '../../features/marketplace/presentation/order_details_screen.dart';
import '../../features/marketplace/presentation/seller_dashboard_screen.dart';
import '../../features/marketplace/presentation/manage_products_screen.dart';
import '../../features/marketplace/presentation/manage_orders_screen.dart';
import '../../features/subscriptions/presentation/subscription_plans_screen.dart';
import '../../features/subscriptions/presentation/checkout_screen.dart';
import '../../features/subscriptions/presentation/my_subscription_screen.dart';
import '../../features/accommodation/presentation/accommodation_list_screen.dart';
import '../../features/accommodation/presentation/accommodation_details_screen.dart';
import '../../features/accommodation/presentation/booking_request_screen.dart';
import '../../features/accommodation/presentation/my_bookings_screen.dart';
import '../../features/accommodation/presentation/provider_bookings_screen.dart';
import '../../features/transport/presentation/transport_home_screen.dart';
import '../../features/transport/presentation/transport_providers_screen.dart';
import '../../features/transport/presentation/transport_request_screen.dart';
import '../../features/transport/presentation/my_transport_requests_screen.dart';
import '../../features/transport/presentation/provider_transport_screen.dart';
import '../../features/community/presentation/community_home_screen.dart';
import '../../features/community/presentation/create_post_screen.dart';
import '../../features/community/presentation/post_details_screen.dart';
import '../../features/community/presentation/fan_groups_screen.dart';
import '../../features/community/presentation/predictions_screen.dart';
import '../../features/events/presentation/events_home_screen.dart';
import '../../features/events/presentation/event_details_screen.dart';
import '../../features/events/presentation/my_events_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import 'main_shell.dart';
import 'page_transitions.dart';
import '../../shared/widgets/account_type_guard.dart';
import '../../features/businesses/presentation/business_wizard_screen.dart';
import '../../features/tourism/presentation/country_explore_page.dart';
import '../../features/authentication/presentation/forgot_password_screen.dart';
import '../../features/authentication/presentation/reset_password_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
    GoRoute(path: '/onboarding', builder: (_, __) => const WelcomeScreen()),
    GoRoute(path: '/language', builder: (_, __) => const LanguageCountryScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(
  path: '/forgot-password',
  builder: (_, __) => const ForgotPasswordScreen(),
),
GoRoute(
  path: '/reset-password',
  builder: (_, state) {
    final email = state.uri.queryParameters['email'] ?? '';
    return ResetPasswordScreen(email: email);
  },
),
    GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
    GoRoute(
  path: '/auth/verify',
  builder: (_, state) {
    final q = state.uri.queryParameters;
    return OtpVerificationScreen(
      email: q['email'],
      phone: q['phone'],
      accountType: q['accountType'] ?? 'fan',
      dashboardDestination: q['dest'] ?? '/home',
    );
  },
),

    ShellRoute(
      builder: (context, state, child) => MainShell(
        currentPath: state.uri.path,
        child: child,
      ),
      routes: [
        GoRoute(path: '/home', builder: (_, __) => const HomeFeedScreen()),
        GoRoute(path: '/football', builder: (_, __) => const FootballHomeScreen()),
        GoRoute(path: '/explore', builder: (_, __) => const ExploreScreen()),
        GoRoute(
  path: '/explore/country/:isoCode',
  builder: (_, state) {
    final iso = state.pathParameters['isoCode'] ?? 'TZ';
    final name = state.uri.queryParameters['name'] ?? 'Tanzania';
    final flag = state.uri.queryParameters['flag'] ?? '🇹🇿';
    return CountryExplorePage(
      countryIsoCode: iso,
      countryName: name,
      countryFlag: flag,
    );
  },
),
        GoRoute(
  path: '/explore/map',
  builder: (_, __) => const ExploreMapScreen(),
),
        GoRoute(path: '/community', builder: (_, __) => const CommunityHomeScreen()),
        GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
      ],
    ),
GoRoute(
  path: '/business/dashboard',
  builder: (_, __) => const AccountTypeGuard(
    requiredAccountType: 'business',
    child: BusinessDashboardScreen(),
  ),
),
GoRoute(
  path: '/provider/dashboard',
  builder: (_, __) => const AccountTypeGuard(
    requiredAccountType: 'provider',
    child: ProviderDashboardScreen(),
  ),
),
    GoRoute(path: '/football/fixtures', builder: (_, __) => const FixturesScreen()),
    GoRoute(path: '/football/standings', builder: (_, __) => const StandingsScreen()),
    GoRoute(path: '/football/teams', builder: (_, __) => const TeamsScreen()),
    GoRoute(path: '/football/matches/:id', pageBuilder: (_, s) => SlideFadeTransition(child: MatchDetailsScreen(matchId: s.pathParameters['id']!))),

    GoRoute(path: '/explore/saved', builder: (_, __) => const SavedPlacesScreen()),
    GoRoute(path: '/explore/destinations/:id', pageBuilder: (_, s) => SlideFadeTransition(child: DestinationDetailsScreen(destinationId: s.pathParameters['id']!))),
    GoRoute(path: '/countries/:isoCode', builder: (_, s) => CountryDetailsScreen(isoCode: s.pathParameters['isoCode']!)),
    GoRoute(path: '/tour-guides', builder: (_, __) => const TourGuidesScreen()),
    GoRoute(path: '/tour-guides/:id', builder: (_, s) => GuideProfileScreen(guideId: s.pathParameters['id']!)),

    GoRoute(path: '/businesses', builder: (_, __) => const BusinessDirectoryScreen()),
    GoRoute(
  path: '/businesses/register',
  builder: (_, __) => const BusinessWizardScreen(),
),
GoRoute(
  path: '/providers/register',
  builder: (_, __) => const ProviderWizardScreen(),
),
    GoRoute(path: '/businesses/mine', builder: (_, __) => const MyBusinessesScreen()),
    GoRoute(path: '/businesses/:id', builder: (_, s) => BusinessDetailsScreen(businessId: s.pathParameters['id']!)),

    GoRoute(path: '/marketplace', builder: (_, __) => const MarketplaceHomeScreen()),
    GoRoute(path: '/marketplace/products/:id', pageBuilder: (_, s) => SlideFadeTransition(child: ProductDetailsScreen(productId: s.pathParameters['id']!))),
    GoRoute(path: '/marketplace/cart', builder: (_, __) => const CartScreen()),
    GoRoute(path: '/marketplace/checkout', pageBuilder: (_, __) => ModalSheetTransition(child: const CheckoutScreen())),
    GoRoute(path: '/marketplace/orders', builder: (_, __) => const MyOrdersScreen()),
    GoRoute(path: '/marketplace/orders/:id', builder: (_, s) => OrderDetailsScreen(orderId: s.pathParameters['id']!)),
    GoRoute(path: '/marketplace/seller', builder: (_, __) => const SellerDashboardScreen()),
    GoRoute(path: '/marketplace/seller/products/:businessId', builder: (_, s) => ManageProductsScreen(businessId: s.pathParameters['businessId']!)),
    GoRoute(path: '/marketplace/seller/orders/:businessId', builder: (_, s) => ManageOrdersScreen(businessId: s.pathParameters['businessId']!)),

    GoRoute(path: '/subscriptions/plans/:businessId', builder: (_, s) => SubscriptionPlansScreen(businessId: s.pathParameters['businessId']!)),
    GoRoute(path: '/subscriptions/checkout/:businessId/:planId', builder: (_, s) => SubscriptionCheckoutScreen(businessId: s.pathParameters['businessId']!, planId: s.pathParameters['planId']!)),
    GoRoute(path: '/subscriptions/me/:businessId', builder: (_, s) => MySubscriptionScreen(businessId: s.pathParameters['businessId']!)),

    GoRoute(path: '/accommodations', builder: (_, __) => const AccommodationListScreen()),
    GoRoute(path: '/accommodations/:id', builder: (_, s) => AccommodationDetailsScreen(accommodationId: s.pathParameters['id']!)),
    GoRoute(path: '/accommodations/:id/book/:unitId', builder: (_, s) => BookingRequestScreen(accommodationId: s.pathParameters['id']!, unitId: s.pathParameters['unitId']!)),
    GoRoute(path: '/bookings/me', builder: (_, __) => const MyBookingsScreen()),
    GoRoute(path: '/provider/bookings/:businessId', builder: (_, s) => ProviderBookingsScreen(businessId: s.pathParameters['businessId']!)),

    GoRoute(path: '/transport', builder: (_, __) => const TransportHomeScreen()),
    GoRoute(path: '/transport/providers', builder: (_, s) => TransportProvidersScreen(categoryId: s.uri.queryParameters['categoryId'])),
    GoRoute(path: '/transport/providers/:id', builder: (_, s) => TransportRequestScreen(providerId: s.pathParameters['id']!)),
    GoRoute(path: '/transport/requests/me', builder: (_, __) => const MyTransportRequestsScreen()),
    GoRoute(path: '/provider/transport/:businessId', builder: (_, s) => ProviderTransportScreen(businessId: s.pathParameters['businessId']!)),

    GoRoute(path: '/community/create', pageBuilder: (_, __) => ModalSheetTransition(child: const CreatePostScreen())),
    GoRoute(path: '/community/posts/:id', pageBuilder: (_, s) => SlideFadeTransition(child: PostDetailsScreen(postId: s.pathParameters['id']!))),
    GoRoute(path: '/community/groups', builder: (_, __) => const FanGroupsScreen()),
    GoRoute(path: '/community/predictions', builder: (_, __) => const PredictionsScreen()),

    GoRoute(path: '/events', builder: (_, __) => const EventsHomeScreen()),
    GoRoute(path: '/events/me', builder: (_, __) => const MyEventsScreen()),
    GoRoute(path: '/events/:id', pageBuilder: (_, s) => SlideFadeTransition(child: EventDetailsScreen(eventId: s.pathParameters['id']!))),

    GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    GoRoute(path: '/profile/edit', builder: (_, __) => const EditProfileScreen()),
    GoRoute(
  path: '/fan/preferences',
  builder: (_, __) => const FanPreferencesScreen(),
),
  ],
);