import 'package:palvo/features/profile/models/space.dart';

// TODO: replace with spaces fetched from the API.
// Shaped like the spaces list API response so parsing is exercised too.
const List<Map<String, dynamic>> _sampleSpacesJson = [
  {
    'id': '7375712d-1ac3-433a-ba4c-03d6e682e782',
    'name': 'Family',
    'slug': 'family',
    'type': 'community',
    'template': null,
    'allowed_email_domain': null,
    'plan': 'free',
    'created_by': '81f0a3ad-9899-47fb-8e5b-e7c08fddc808',
    'created_at': '2026-10-02T15:39:22.474038Z',
    'updated_at': '2026-10-02T15:39:22.474043Z',
    'role': 'owner',
    'status': 'verified',
  },
  {
    'id': 'b1c2d3e4-0000-4000-8000-000000000002',
    'name': 'Sunrise Clinic',
    'slug': 'sunrise-clinic',
    'type': 'organization',
    'template': null,
    'allowed_email_domain': 'sunriseclinic.com',
    'plan': 'free',
    'created_by': '81f0a3ad-9899-47fb-8e5b-e7c08fddc808',
    'created_at': '2026-09-20T10:00:00.000000Z',
    'updated_at': '2026-09-20T10:00:00.000000Z',
    'role': 'admin',
    'status': 'verified',
  },
  {
    'id': 'b1c2d3e4-0000-4000-8000-000000000003',
    'name': 'Green Park Residents',
    'slug': 'green-park-residents',
    'type': 'community',
    'template': null,
    'allowed_email_domain': null,
    'plan': 'free',
    'created_by': 'a0000000-0000-4000-8000-000000000001',
    'created_at': '2026-09-15T08:30:00.000000Z',
    'updated_at': '2026-09-15T08:30:00.000000Z',
    'role': 'member',
    'status': 'verified',
  },
  {
    'id': 'b1c2d3e4-0000-4000-8000-000000000004',
    'name': 'Metro Pharmacy',
    'slug': 'metro-pharmacy',
    'type': 'organization',
    'template': null,
    'allowed_email_domain': null,
    'plan': 'free',
    'created_by': 'a0000000-0000-4000-8000-000000000002',
    'created_at': '2026-10-01T12:00:00.000000Z',
    'updated_at': '2026-10-01T12:00:00.000000Z',
    'role': 'member',
    'status': 'pending',
  },
];

List<Space> loadSampleSpaces() => _sampleSpacesJson.map(Space.fromJson).toList();
