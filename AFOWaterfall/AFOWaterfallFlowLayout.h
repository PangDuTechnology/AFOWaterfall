//
//  AFOWaterfallFlowLayout.h
//  AFOWaterfall
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class AFOWaterfallFlowLayout;

/// 瀑布流布局回调，由 `UICollectionView.delegate` 实现（可与 `UICollectionViewDataSource` 为同一对象）。
@protocol AFOWaterfallLayoutDelegate <UICollectionViewDelegate>

@required
/// 在给定列宽下返回该 cell 的高度（宽度由布局根据列数与间距计算）。
- (CGFloat)collectionView:(UICollectionView *)collectionView
                   layout:(UICollectionViewLayout *)collectionViewLayout
   heightForItemAtIndexPath:(NSIndexPath *)indexPath
                itemWidth:(CGFloat)itemWidth;

@optional
- (NSInteger)collectionView:(UICollectionView *)collectionView
                       layout:(UICollectionViewLayout *)collectionViewLayout
      columnCountForSection:(NSInteger)section;

- (CGFloat)collectionView:(UICollectionView *)collectionView
                   layout:(UICollectionViewLayout *)collectionViewLayout
minimumColumnSpacingForSectionAtIndex:(NSInteger)section;

- (CGFloat)collectionView:(UICollectionView *)collectionView
                   layout:(UICollectionViewLayout *)collectionViewLayout
minimumInteritemSpacingForSectionAtIndex:(NSInteger)section;

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView
                        layout:(UICollectionViewLayout *)collectionViewLayout
        insetForSectionAtIndex:(NSInteger)section;

@end

/// 多列瀑布流：每行 item 落在当前最短的那一列。
@interface AFOWaterfallFlowLayout : UICollectionViewLayout

/// 未实现 `columnCountForSection:` 时使用的默认列数，默认 2。
@property (nonatomic, assign) IBInspectable NSInteger defaultColumnCount;

/// 默认列间距（section 未实现 delegate 时），默认 8。
@property (nonatomic, assign) IBInspectable CGFloat defaultColumnSpacing;

/// 默认行间距，默认 8。
@property (nonatomic, assign) IBInspectable CGFloat defaultLineSpacing;

/// 默认 section 内边距，默认 UIEdgeInsets(8,8,8,8)。
@property (nonatomic, assign) IBInspectable UIEdgeInsets defaultSectionInset;

@end

NS_ASSUME_NONNULL_END
