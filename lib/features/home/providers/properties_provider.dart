import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:byd_properties/core/supabase_service.dart';

// ── Property Model ───────────────────────────────────────────────────────────
class Property {
  final String id;
  final String title;
  final String? type;
  final String? status;
  final double? price;
  final double? priceRent;
  final String? currency;
  final String? location;
  final int? bedrooms;
  final int? bathrooms;
  final double? area;
  final List<String> images;
  final bool isFeatured;
  final bool isApproved;

  const Property({
    required this.id,
    required this.title,
    this.type,
    this.status,
    this.price,
    this.priceRent,
    this.currency,
    this.location,
    this.bedrooms,
    this.bathrooms,
    this.area,
    required this.images,
    this.isFeatured = false,
    this.isApproved = false,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    List<String> images = [];
    if (rawImages is List) {
      images = rawImages.map((e) => e.toString()).toList();
    }

    return Property(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Untitled Property',
      type: json['type']?.toString(),
      status: json['status']?.toString(),
      price: (json['price'] as num?)?.toDouble(),
      priceRent: (json['price_rent'] as num?)?.toDouble(),
      currency: json['currency']?.toString() ?? 'RWF',
      location: json['location']?.toString(),
      bedrooms: (json['bedrooms'] as num?)?.toInt(),
      bathrooms: (json['bathrooms'] as num?)?.toInt(),
      area: (json['area'] as num?)?.toDouble(),
      images: images,
      isFeatured: json['is_featured'] == true,
      isApproved: json['is_approved'] == true,
    );
  }

  String get formattedPrice {
    if (price == null || price == 0) return 'Price on request';
    final cur = currency ?? 'RWF';
    return '$cur ${_formatNumber(price!)}';
  }

  String get formattedRentPrice {
    if (priceRent == null || priceRent == 0) return '';
    final cur = currency ?? 'RWF';
    return '$cur ${_formatNumber(priceRent!)} / mo';
  }

  String get statusLabel {
    switch (status) {
      case 'for-sale': return 'For Sale';
      case 'for-rent': return 'For Rent';
      case 'for-sale-and-rent': return 'For Sale & Rent';
      case 'under-construction': return 'Under Construction';
      default: return status ?? '';
    }
  }

  String _formatNumber(double n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) {
      // Format with commas
      final parts = n.toInt().toString().split('');
      final result = StringBuffer();
      for (int i = 0; i < parts.length; i++) {
        if (i > 0 && (parts.length - i) % 3 == 0) result.write(',');
        result.write(parts[i]);
      }
      return result.toString();
    }
    return n.toStringAsFixed(0);
  }
}

// ── Providers ───────────────────────────────────────────────────────────────

/// All approved, non-under-construction properties
final propertiesProvider = FutureProvider<List<Property>>((ref) async {
  final client = SupabaseService.client;
  final response = await client
      .from('properties')
      .select('*')
      .eq('is_approved', true)
      .not('status', 'in', '("under-construction","completed")')
      .order('created_at', ascending: false);

  return (response as List)
      .map((json) => Property.fromJson(json as Map<String, dynamic>))
      .toList();
});

/// Featured properties (is_featured = true) for hero carousel
final featuredPropertiesProvider = FutureProvider<List<Property>>((ref) async {
  final client = SupabaseService.client;
  try {
    final response = await client
        .from('properties')
        .select('*')
        .eq('is_approved', true)
        .eq('is_featured', true)
        .order('created_at', ascending: false)
        .limit(5);

    final list = (response as List)
        .map((json) => Property.fromJson(json as Map<String, dynamic>))
        .toList();

    // Fallback: if no featured, show latest 3 approved
    if (list.isEmpty) {
      final fallback = await client
          .from('properties')
          .select('*')
          .eq('is_approved', true)
          .order('created_at', ascending: false)
          .limit(3);

      return (fallback as List)
          .map((json) => Property.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    return list;
  } catch (_) {
    return [];
  }
});
