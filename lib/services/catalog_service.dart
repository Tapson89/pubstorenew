import '../models/models.dart';
import 'supabase_client.dart';

/// Catalog reads. Mirrors `src/data/products.ts` + `src/hooks/useInfiniteProducts.ts`.
class CatalogService {
  const CatalogService();

  Future<List<Product>> fetchProducts({
    int page = 0,
    int pageSize = 30,
    String? category,
    String? search,
    String sortBy = 'newest',
    String tradeMode = 'all',
    String? supplierId,
  }) async {
    final from = page * pageSize;
    final to = from + pageSize - 1;

    dynamic query = supabase
        .from('products')
        .select('id, supplier_id, title, image, gallery, price, original_price, '
            'category_slug, badge, free_shipping, moq, unit, lead_time, ship_from, '
            'rating, review_count, sold, deal_ends_at, ad_has_reel, ad_headline, '
            'ad_tagline, suppliers!inner(name, verified, gold, country, '
            'location_address, latitude, longitude, trade_type)')
        .eq('active', true);

    if (category != null && category.isNotEmpty && category != 'all') {
      query = query.eq('category_slug', category);
    }
    if (supplierId != null && supplierId.isNotEmpty) {
      query = query.eq('supplier_id', supplierId);
    }
    if (tradeMode == 'wholesale') {
      query = query.gt('moq', 1);
    } else if (tradeMode == 'retail') {
      query = query.lte('moq', 1);
    }
    if (search != null && search.trim().isNotEmpty) {
      final term = search.replaceAll(RegExp(r'[% ,]+'), ' ').trim();
      if (term.isNotEmpty) {
        final like = '%$term%';
        query = query.or('title.ilike.$like,category_slug.ilike.$like,badge.ilike.$like');
      }
    }

    switch (sortBy) {
      case 'sold':
        query = query.order('sold', ascending: false);
        break;
      case 'price_asc':
        query = query.order('price', ascending: true);
        break;
      case 'price_desc':
        query = query.order('price', ascending: false);
        break;
      case 'rating':
        query = query.order('rating', ascending: false);
        break;
      default:
        query = query.order('created_at', ascending: false);
    }

    final rows = await query.range(from, to);
    return (rows as List)
        .map((r) => Product.fromRow(r as Map<String, dynamic>))
        .toList();
  }

  Future<List<Category>> fetchCategories() async {
    final rows = await supabase
        .from('categories')
        .select('id, name, slug, icon')
        .order('sort_order');
    final data = (rows as List)
        .map((r) => Category.fromRow(r as Map<String, dynamic>))
        .toList();
    return data.isEmpty ? fallbackCategories : data;
  }
}

const catalog = CatalogService();

final fallbackCategories = <Category>[

];
