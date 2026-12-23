import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/shop_cubit.dart';
import '../l10n/strings.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';
import '../widgets/product_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState()=>_HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int index=0;
  @override Widget build(BuildContext context) {
    final shop=context.watch<ShopCubit>().state;
    final lang=shop.language;
    return Scaffold(
      appBar:AppBar(
        title:Row(children:[
          Container(width:36,height:36,decoration:BoxDecoration(color:Theme.of(context).colorScheme.primary,borderRadius:BorderRadius.circular(12)),
            child:Icon(Icons.bolt_rounded,color:Theme.of(context).colorScheme.onPrimary)),
          const SizedBox(width:10), const Text('TechShop',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:-.8)),
        ]), centerTitle:false,
        actions:[IconButton(onPressed:()=>setState(()=>index=3),icon:const Icon(Icons.account_circle_outlined))],
      ),
      body:SafeArea(top:false,bottom:false,child:IndexedStack(index:index,children:const [
        CatalogScreen(), FavoritesScreen(), CartScreen(), ProfileScreen(),
      ])),
      bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:(v)=>setState(()=>index=v),
        destinations:[
          NavigationDestination(icon:const Icon(Icons.grid_view_outlined),selectedIcon:const Icon(Icons.grid_view_rounded),label:tr('catalog',lang)),
          NavigationDestination(icon:const Icon(Icons.favorite_border),selectedIcon:const Icon(Icons.favorite),label:tr('favorites',lang)),
          NavigationDestination(icon:Badge(isLabelVisible:shop.count>0,label:AnimatedSwitcher(
            duration:const Duration(milliseconds:180),child:Text('${shop.count}',key:ValueKey(shop.count))),
            child:const Icon(Icons.shopping_bag_outlined)), selectedIcon:const Icon(Icons.shopping_bag),label:tr('cart',lang)),
          NavigationDestination(icon:const Icon(Icons.person_outline),selectedIcon:const Icon(Icons.person),label:tr('profile',lang)),
        ]),
    );
  }
}

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyView(this.icon,this.text,{super.key});
  @override Widget build(BuildContext context)=>Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
    Icon(icon,size:48,color:Theme.of(context).colorScheme.outline),const SizedBox(height:12),Text(text,textAlign:TextAlign.center)
  ]));
}
class ProductGrid extends StatelessWidget {
  final List<Product> items;
  final String prefix;
  const ProductGrid(this.items,this.prefix,{super.key});
  @override Widget build(BuildContext context)=>GridView.builder(
    padding:const EdgeInsets.fromLTRB(16,8,16,20),
    gridDelegate:const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent:260,mainAxisExtent:252,mainAxisSpacing:12,crossAxisSpacing:12),
    itemCount:items.length,itemBuilder:(_,i)=>ProductTile(items[i],heroPrefix:prefix,key:ValueKey(items[i].id)));
}

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});
  @override Widget build(BuildContext context) {
    final lang=context.watch<ShopCubit>().state.language;
    final scheme=Theme.of(context).colorScheme;
    return BlocBuilder<CatalogCubit,CatalogState>(builder:(context,state){
      final cubit=context.read<CatalogCubit>();
      final categories=ProductRepository.categories.where((c)=>state.products.any((p)=>p.category==c));
      return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Padding(padding:const EdgeInsets.fromLTRB(18,14,18,10),child:Text(tr('catalog',lang),
          style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w900,letterSpacing:-1))),
        Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:TextField(
          onChanged:cubit.search, decoration:InputDecoration(hintText:tr('search',lang),prefixIcon:const Icon(Icons.search_rounded),fillColor:scheme.surface))),
        SizedBox(height:62,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:16),
          children:[for(final cat in <String?>[null,...categories])Padding(padding:const EdgeInsets.only(right:8),child:
            ChoiceChip(label:Text(tr(cat??'all',lang)),selected:state.category==cat,onSelected:(_)=>cubit.category(cat)))],
        )),
        Padding(padding:const EdgeInsets.symmetric(horizontal:18),child:Row(children:[
          Expanded(child:Text('${tr('products',lang)} · ${state.visible.length}',style:TextStyle(color:scheme.onSurfaceVariant,fontWeight:FontWeight.w600))),
          PopupMenuButton<String>(tooltip:tr('sort',lang),onSelected:cubit.sort,
            itemBuilder:(_)=>['default','low','high','rating'].map((s)=>PopupMenuItem(value:s,child:Text(tr(s,lang)))).toList(),
            child:Row(children:[Icon(Icons.sort,color:scheme.primary),const SizedBox(width:5),Text(tr('sort',lang))])),
        ])),
        const SizedBox(height:6),
        Expanded(child: switch(state.status){
          CatalogStatus.loading=>const Center(child:CircularProgressIndicator()),
          CatalogStatus.failure=>Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
            const Icon(Icons.cloud_off,size:46), const SizedBox(height:10),Text(tr('error',lang),textAlign:TextAlign.center),
            const SizedBox(height:12),FilledButton.icon(onPressed:cubit.load,icon:const Icon(Icons.refresh),label:Text(tr('retry',lang))),
          ]))),
          CatalogStatus.ready=>state.visible.isEmpty?EmptyView(Icons.search_off,tr('empty',lang)):ProductGrid(state.visible,'catalog'),
        }),
      ]);
    });
  }
}
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override Widget build(BuildContext context) {
    final s=context.watch<ShopCubit>().state;
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Padding(padding:const EdgeInsets.all(18),child:Text(tr('favorites',s.language),style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w900))),
      Expanded(child:s.favorites.isEmpty?EmptyView(Icons.favorite_border,tr('emptyFavorites',s.language)):ProductGrid(s.favorites,'favorite')),
    ]);
  }
}
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override Widget build(BuildContext context) {
    final s=context.watch<ShopCubit>().state;
    final cubit=context.read<ShopCubit>();
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Padding(padding:const EdgeInsets.all(18),child:Text(tr('cart',s.language),style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w900))),
      Expanded(child:s.cart.isEmpty?EmptyView(Icons.shopping_bag_outlined,tr('emptyCart',s.language)):
        ListView.separated(padding:const EdgeInsets.all(16),itemCount:s.cart.length,separatorBuilder:(_,__)=>const SizedBox(height:10),itemBuilder:(context,index){
          final item=s.cart[index];
          return Card(elevation:0,child:Padding(padding:const EdgeInsets.all(10),child:Row(children:[
            SizedBox(width:80,height:90,child:ProductImage(item.product)),
            const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(item.product.title,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w700)),
              Text(price(item.total),style:const TextStyle(fontSize:16,fontWeight:FontWeight.w800)),
              Row(children:[
                IconButton(tooltip:tr('remove',s.language),onPressed:()=>cubit.setQuantity(item.product.id,item.quantity-1),icon:const Icon(Icons.remove_circle_outline)),
                Text('${item.quantity}'),
                IconButton(onPressed:()=>cubit.setQuantity(item.product.id,item.quantity+1),icon:const Icon(Icons.add_circle_outline)),
              ]),
            ])),
            IconButton(tooltip:tr('delete',s.language),onPressed:()=>cubit.setQuantity(item.product.id,0),icon:const Icon(Icons.delete_outline)),
          ])));
        })),
      if(s.cart.isNotEmpty) Padding(padding:const EdgeInsets.fromLTRB(16,8,16,14),child:Card(elevation:0,
        child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
          Row(children:[Expanded(child:Text(tr('total',s.language),style:const TextStyle(fontWeight:FontWeight.w700))),
            Text(price(s.total),style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w900))]),
          const SizedBox(height:8),Text(tr('cartNote',s.language),style:Theme.of(context).textTheme.bodySmall),
        ])))),
    ]);
  }
}
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override State<ProfileScreen> createState()=>_ProfileScreenState();
}
class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController name,phone;
  @override void initState() {
    super.initState();final s=context.read<ShopCubit>().state;
    name=TextEditingController(text:s.name);phone=TextEditingController(text:s.phone);
  }
  @override void dispose(){name.dispose();phone.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final state=context.watch<ShopCubit>().state;
    final lang=state.language;
    final cubit=context.read<ShopCubit>();
    return ListView(padding:const EdgeInsets.all(18),children:[
      Text(tr('profile',lang),style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w900)),
      const SizedBox(height:16),
      Card(elevation:0,child:Padding(padding:const EdgeInsets.all(18),child:Column(children:[
        CircleAvatar(radius:30,backgroundColor:Theme.of(context).colorScheme.primaryContainer,child:const Icon(Icons.person_outline,size:32)),
        const SizedBox(height:10),Text(state.name.isEmpty?tr('guest',lang):state.name,style:Theme.of(context).textTheme.titleLarge),
        const SizedBox(height:4),Text(tr('demo',lang),textAlign:TextAlign.center,style:Theme.of(context).textTheme.bodySmall),
        const SizedBox(height:20),
        TextField(controller:name,decoration:InputDecoration(labelText:tr('name',lang),prefixIcon:const Icon(Icons.badge_outlined))),
        const SizedBox(height:12),
        TextField(controller:phone,keyboardType:TextInputType.phone,decoration:InputDecoration(labelText:tr('phone',lang),prefixIcon:const Icon(Icons.phone_outlined))),
        const SizedBox(height:12),
        SizedBox(width:double.infinity,child:FilledButton(onPressed:(){
          cubit.saveProfile(name.text.trim(),phone.text.trim());
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('saved',lang))));
        },child:Text(tr('save',lang)))),
      ]))),
      const SizedBox(height:20),Text(tr('settings',lang),style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold)),
      Card(elevation:0,child:Column(children:[
        ListTile(leading:const Icon(Icons.language),title:Text(tr('language',lang)),
          trailing:DropdownButton<String>(value:lang,onChanged:(v){if(v!=null)cubit.setLanguage(v);},
            items:const [DropdownMenuItem(value:'ru',child:Text('Русский')),DropdownMenuItem(value:'kk',child:Text('Қазақша')),DropdownMenuItem(value:'en',child:Text('English'))])),
        SwitchListTile(secondary:const Icon(Icons.dark_mode_outlined),title:Text(tr('theme',lang)),value:state.dark,onChanged:cubit.setDark),
      ])),
    ]);
  }
}
