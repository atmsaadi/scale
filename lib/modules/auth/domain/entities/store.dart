class Store {
  final String id;
  final String userId;
  final String name;
  final String slug;
  final String? description;
  final String? phone;
  final String? whatsapp;
  final String? wilaya;
  final String? daira;
  final String? commune;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? logoUrl;
  final String? bannerUrl;
  final String? facebookUrl;
  final String? instagramUrl;
  final String? tiktokUrl;
  final bool isDeliveryEnabled;
  final bool isFreeDeliveryEnabled;
  final String? deliveryNotes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Store({
    required this.id,
    required this.userId,
    required this.name,
    required this.slug,
    this.description,
    this.phone,
    this.whatsapp,
    this.wilaya,
    this.daira,
    this.commune,
    this.address,
    this.latitude,
    this.longitude,
    this.logoUrl,
    this.bannerUrl,
    this.facebookUrl,
    this.instagramUrl,
    this.tiktokUrl,
    this.isDeliveryEnabled = false,
    this.isFreeDeliveryEnabled = false,
    this.deliveryNotes,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
}
