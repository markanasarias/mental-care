import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mentalcare/config/app_color.dart';
import 'package:mentalcare/config/app_text.dart';

class TopSellingItemListWithItemInfo extends StatelessWidget {
final List<String> items;
final List<double> values; // items sold
final List<double> profits; // total profit per item

const TopSellingItemListWithItemInfo({
super.key,
required this.items,
required this.values,
required this.profits,
});

@override
Widget build(BuildContext context) {
// Combine items, values, and profits, sort descending by value
final combined = List.generate(
items.length,
(index) => {
'item': items[index],
'value': values[index],
'profit': profits[index],
},
);
combined.sort((a, b) => (b['value'] as double).compareTo(a['value'] as double));
final top5 = combined.take(5).toList();

return ListView.separated(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  itemCount: top5.length,
  separatorBuilder: (context, index) => Divider(color: Colors.grey[300]),
  itemBuilder: (context, index) {
    final item = top5[index];
    return ListTile(
      title: Text(item['item'] as String, style: AppTextStyles.subtitle),
      subtitle: Text('${(item['value'] as double).toInt()} Items Sold', style: AppTextStyles.caption),
      trailing: Text('${(item['profit'] as double).toStringAsFixed(2)}', style: AppTextStyles.caption),
    );
  },
);

}
}
