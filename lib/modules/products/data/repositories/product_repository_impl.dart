import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final SupabaseClient _supabase;

  const ProductRepositoryImpl(this._supabase);

  @override
  Future<List<Product>> getProducts(String storeId) async {
    final response = await _supabase
        .from('products')
        .select()
        .eq('store_id', storeId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => ProductModel.fromJson(json)).toList();
  }

  @override
  Future<Product> getProductById(String id) async {
    final response = await _supabase
        .from('products')
        .select()
        .eq('id', id)
        .single();

    return ProductModel.fromJson(response);
  }

  @override
  Future<void> createProduct(Product product) async {
    final model = ProductModel(
      id: product.id,
      storeId: product.storeId,
      name: product.name,
      category: product.category,
      description: product.description,
      price: product.price,
      imageUrl: product.imageUrl,
      isAvailable: product.isAvailable,
      colorsCount: product.colorsCount,
      sizesCount: product.sizesCount,
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
    );
    
    await _supabase.from('products').insert(model.toJson());
  }

  @override
  Future<void> updateProduct(Product product) async {
     final model = ProductModel(
      id: product.id,
      storeId: product.storeId,
      name: product.name,
      category: product.category,
      description: product.description,
      price: product.price,
      imageUrl: product.imageUrl,
      isAvailable: product.isAvailable,
      colorsCount: product.colorsCount,
      sizesCount: product.sizesCount,
      createdAt: product.createdAt,
      updatedAt: DateTime.now(),
    );

    await _supabase
        .from('products')
        .update(model.toJson())
        .eq('id', product.id);
  }

  @override
  Future<void> deleteProduct(String id) async {
    await _supabase.from('products').delete().eq('id', id);
  }
}
