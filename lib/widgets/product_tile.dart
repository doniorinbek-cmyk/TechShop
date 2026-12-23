import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product.dart';
import '../cubit/shop_cubit.dart';
import '../l10n/strings.dart';

String price(double value) => '\$' + value.toStringAsFixed(2);

class ProductImage extends StatelessWidget {
  final Product product;
  const ProductImage(this.product,{super.key});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHigh,
      borderRadius:BorderRadius.circular(18)),
    padding: const EdgeInsets.all(10),
    child: product.thumbnail.isEmpty
      ? const Center(child: Icon(Icons.devices_other_rounded,size:58))
      : Image.network(product.thumbnail,fit:BoxFit.contain, errorBuilder: (_,__,___) =>
          const Center(child:Icon(Icons.devices_other_rounded,size:58)),
          loadingBuilder:(context,child,event)=>event==null?child:
          const Center(child:SizedBox(width:24,height:24,child:CircularProgressIndicator(strokeWidth:2)))),
  );
}

void addToCart(BuildContext context, Product product) {
  final shop = context.read<ShopCubit>();
  shop.add(product);
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content:Text(tr('added',shop.state.language)),
      behavior:SnackBarBehavior.floating,duration:const Duration(seconds:1)));
}

class ProductTile extends StatelessWidget {
  final Product product;
  final String heroPrefix;
  const ProductTile(this.product,{required this.heroPrefix,super.key});
  @override
  Widget build(BuildContext context) {
    final state=context.watch<ShopCubit>().state;
    final scheme=Theme.of(context).colorScheme;
    final heroTag='${heroPrefix}_${product.id}';
    return Card(elevation:0, margin:EdgeInsets.zero, clipBehavior:Clip.antiAlias,
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22)),
      child:InkWell(onTap:()=>Navigator.of(context).push(MaterialPageRoute(
        builder:(_)=>ProductDetails(product,heroTag:heroTag))),
        child:Padding(padding:const EdgeInsets.all(10),child:Column(
          crossAxisAlignment:CrossAxisAlignment.start,children:[
          Expanded(child:Stack(children:[
            Positioned.fill(child:Hero(tag:heroTag,child:ProductImage(product))),
            Positioned(top:4,right:4,child:Material(color:scheme.surface,shape:const CircleBorder(),
              child:IconButton(icon:Icon(state.isFavorite(product.id)?Icons.favorite:Icons.favorite_border,
                color:state.isFavorite(product.id)?Colors.redAccent:null),onPressed:()=>context.read<ShopCubit>().toggleFavorite(product)))),
          ])),
          const SizedBox(height:8),
          Text(tr(product.category,state.language),style:TextStyle(color:scheme.primary,fontSize:11,fontWeight:FontWeight.w700)),
          const SizedBox(height:3),
          Text(product.title,maxLines:2,overflow:TextOverflow.ellipsis,
            style:const TextStyle(fontSize:14,fontWeight:FontWeight.w600)),
          const SizedBox(height:4),
          Row(children:[const Icon(Icons.star_rounded,color:Colors.amber,size:16),
            Text(product.rating.toStringAsFixed(1),style:const TextStyle(fontSize:12))]),
          Row(children:[
            Expanded(child:Text(price(product.price),style:const TextStyle(fontWeight:FontWeight.w800,fontSize:16))),
            IconButton.filled(onPressed:()=>addToCart(context,product),icon:const Icon(Icons.add_shopping_cart,size:19),
              tooltip:tr('add',state.language)),
          ]),
        ]))),
    );
  }
}

class ProductDetails extends StatelessWidget {
  final Product product;
  final String heroTag;
  const ProductDetails(this.product,{required this.heroTag,super.key});
  @override
  Widget build(BuildContext context) {
    final state=context.watch<ShopCubit>().state;
    final scheme=Theme.of(context).colorScheme;
    return Scaffold(
      appBar:AppBar(title:const Text('TechShop'),actions:[
        IconButton(onPressed:()=>context.read<ShopCubit>().toggleFavorite(product),
          icon:Icon(state.isFavorite(product.id)?Icons.favorite:Icons.favorite_border,color:state.isFavorite(product.id)?Colors.redAccent:null)),
      ]),
      body:ListView(padding:const EdgeInsets.all(20),children:[
        SizedBox(height:300,child:Hero(tag:heroTag,child:ProductImage(product))),
        const SizedBox(height:24),
        Text(tr(product.category,state.language),style:TextStyle(color:scheme.primary,fontWeight:FontWeight.bold)),
        const SizedBox(height:6),
        Text(product.title,style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),
        const SizedBox(height:12),
        Row(children:[const Icon(Icons.star_rounded,color:Colors.amber),Text(product.rating.toStringAsFixed(1))]),
        const SizedBox(height:20),
        Text(tr('description',state.language),style:Theme.of(context).textTheme.titleLarge),
        const SizedBox(height:8),
        Text(product.description,style:Theme.of(context).textTheme.bodyLarge),
      ]),
      bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:Row(children:[
        Expanded(child:Text(price(product.price),style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w800))),
        FilledButton.icon(onPressed:()=>addToCart(context,product),icon:const Icon(Icons.shopping_bag_outlined),label:Text(tr('add',state.language))),
      ]))),
    );
  }
}
