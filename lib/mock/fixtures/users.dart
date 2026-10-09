import 'package:palvo/features/auth/models/user.dart';

/// Password shared by every mock account.
const String mockPassword = 'Password123';

// Shaped like the user API response so parsing is exercised too.
const List<Map<String, dynamic>> _mockUsersJson = [
  {
    'id': '81f0a3ad-9899-47fb-8e5b-e7c08fddc808',
    'name': 'Ravi Kumar',
    'email': 'ravi@palvo.com',
    'avatar_url': null,
    'is_platform_admin': false,
    'created_at': '2026-01-01T09:00:00.000000Z',
  },
  {
    'id': 'a0000000-0000-4000-8000-000000000001',
    'name': 'Anita Sharma',
    'email': 'anita@palvo.com',
    'avatar_url': null,
    'is_platform_admin': false,
    'created_at': '2026-02-10T09:00:00.000000Z',
  },
  {
    'id': 'a0000000-0000-4000-8000-000000000002',
    'name': 'Karthik Raj',
    'email': 'karthik@palvo.com',
    'avatar_url': null,
    'is_platform_admin': false,
    'created_at': '2026-03-05T09:00:00.000000Z',
  },
  {
    'id': 'a0000000-0000-4000-8000-000000000003',
    'name': 'Meena Iyer',
    'email': 'meena@palvo.com',
    'avatar_url': null,
    'is_platform_admin': false,
    'created_at': '2026-04-12T09:00:00.000000Z',
  },
  {
    'id': 'a0000000-0000-4000-8000-000000000004',
    'name': 'John Mathew',
    'email': 'john@palvo.com',
    'avatar_url': null,
    'is_platform_admin': false,
    'created_at': '2026-10-01T09:00:00.000000Z',
  },
];

List<User> mockUsers() => _mockUsersJson.map(User.fromJson).toList();

/// One-time sign-up setup codes, stored without dashes.
const Set<String> mockSetupCodes = {
  'ABCD1234EFGH',
  'PALV0TEST001',
  'WXYZ9876QRST',
};
