import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techshop/cubit/shop_cubit.dart';
import 'package:techshop/models/product.dart';
import 'package:techshop/repositories/product_repository.dart';

const phone=Product(id:1,title:'Phone',description:'Smartphone',category:'smartphones',thumbnail:'',price:20,rating:4);
const laptop=Product(id:2,title:'Laptop',description:'Computer',category:'laptops',thumbnail:'',price:50,rating:5);
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('cart create/update/delete and total',() async {
    SharedPreferences.setMockInitialValues({});
    final shop=ShopCubit(await SharedPreferences.getInstance());
    shop.add(phone);shop.add(phone);shop.add(laptop);
    expect(shop.state.count,3);expect(shop.state.total,90);
    shop.setQuantity(phone.id,1);expect(shop.state.total,70);
    shop.setQuantity(laptop.id,0);expect(shop.state.total,20);
    await shop.close();
  });
  test('settings and favorites restore',() async {
    SharedPreferences.setMockInitialValues({});
    final pref=await SharedPreferences.getInstance();
    final shop=ShopCubit(pref);
    shop.toggleFavorite(phone);shop.setDark(true);shop.setLanguage('kk');
    final restored=ShopCubit(pref);
    expect(restored.state.dark,true);expect(restored.state.language,'kk');
    expect(restored.state.isFavorite(phone.id),true);
    await shop.close();await restored.close();
  });
  test('filter and sort',(){
    expect(ProductRepository.filter([phone,laptop],'lap',null,'default'),[laptop]);
    expect(ProductRepository.filter([phone,laptop],'','smartphones','default'),[phone]);
    expect(ProductRepository.filter([phone,laptop],'',null,'high'),[laptop,phone]);
  });
}
