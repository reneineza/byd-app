import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:byd_properties/features/home/providers/properties_provider.dart';
import 'package:byd_properties/main.dart';

class PropertyCard extends StatelessWidget {
  final Property property;
  final VoidCallback? onTap;

  const PropertyCard({super.key, required this.property, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image ──────────────────────────────────────────────────────
            _PropertyImage(property: property),

            // ── Details ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location
                  if (property.location != null)
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 13, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            property.location!.toUpperCase(),
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              color: Colors.grey[500],
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 6),

                  // Title
                  Text(
                    property.title,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: kNavy,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),

                  // Price
                  Text(
                    property.formattedPrice,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: kGold,
                    ),
                  ),
                  if (property.status == 'for-sale-and-rent' &&
                      property.priceRent != null &&
                      property.priceRent! > 0)
                    Text(
                      'or ${property.formattedRentPrice}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: kNavy.withOpacity(0.5),
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                  const SizedBox(height: 12),

                  // Beds / Baths / Area separator line
                  const Divider(height: 1, color: Color(0xFFF0F0F0)),
                  const SizedBox(height: 10),

                  // Specs row
                  Row(
                    children: [
                      if ((property.bedrooms ?? 0) > 0) ...[
                        _SpecChip(
                            icon: Icons.bed_outlined,
                            label: '${property.bedrooms} Bed'),
                        const SizedBox(width: 12),
                      ],
                      if ((property.bathrooms ?? 0) > 0) ...[
                        _SpecChip(
                            icon: Icons.bathtub_outlined,
                            label: '${property.bathrooms} Bath'),
                        const SizedBox(width: 12),
                      ],
                      if ((property.area ?? 0) > 0)
                        _SpecChip(
                            icon: Icons.straighten_outlined,
                            label: '${property.area!.toInt()} m²'),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // View Details button
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: kGold, width: 1.5),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      'View Details',
                      style: GoogleFonts.inter(
                        color: kGold,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PropertyImage extends StatelessWidget {
  final Property property;
  const _PropertyImage({required this.property});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Image
        SizedBox(
          height: 180,
          width: double.infinity,
          child: property.images.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: property.images.first,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: kCream,
                    child: const Center(
                      child: CircularProgressIndicator(
                          color: kGold, strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (_, __, ___) => _PropertyPlaceholder(),
                )
              : _PropertyPlaceholder(),
        ),

        // Status badge (top left)
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: _statusColor(property.status),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.2), blurRadius: 6),
              ],
            ),
            child: Text(
              property.statusLabel,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),

        // Type badge (top right)
        if (property.type != null)
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.1), blurRadius: 6),
                ],
              ),
              child: Text(
                _typeLabel(property.type!),
                style: GoogleFonts.inter(
                  color: kNavy,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'for-sale': return kGold;
      case 'for-rent': return kNavy;
      case 'for-sale-and-rent': return kGold; // gradient would need shader
      default: return Colors.grey[800]!;
    }
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'land': return 'LAND PLOT';
      default: return type.toUpperCase();
    }
  }
}

class _PropertyPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: kCream,
      child: Center(
        child: Icon(Icons.home_work_outlined, size: 48, color: kNavy.withOpacity(0.15)),
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SpecChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: kGold),
        const SizedBox(width: 3),
        Text(label,
            style: GoogleFonts.inter(
                fontSize: 11, color: Colors.grey[600], fontWeight: FontWeight.w500)),
      ],
    );
  }
}
