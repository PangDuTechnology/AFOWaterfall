//
//  AFOWaterfallCollectionViewController.h
//  AFOWaterfall
//

#import <UIKit/UIKit.h>
#import "AFOWaterfallFlowLayout.h"

NS_ASSUME_NONNULL_BEGIN

/// 已接好 `AFOWaterfallFlowLayout` 与 `UIRefreshControl` 的基类；子类注册 cell 并实现数据源与高度回调。
/// 也可直接使用 `AFOWaterfallFlowLayout`，自行创建 `UICollectionView` 并添加刷新控件。
@interface AFOWaterfallCollectionViewController : UIViewController <UICollectionViewDataSource, UICollectionViewDelegate, AFOWaterfallLayoutDelegate>

@property (nonatomic, strong, readonly) AFOWaterfallFlowLayout *waterfallLayout;
@property (nonatomic, strong, readonly) UICollectionView *collectionView;
@property (nonatomic, strong, readonly) UIRefreshControl *pullToRefreshControl;

/// 是否启用下拉刷新，默认 YES。为 NO 时不挂载 `UIRefreshControl`。
@property (nonatomic, assign) BOOL pullToRefreshEnabled;

/// 结束下拉刷新动画；在异步加载完成后调用。
- (void)endPullToRefresh;

/// `reloadData` 并失效瀑布流布局。
- (void)reloadWaterfall;

#pragma mark - 子类实现（数据源）

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section;
- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath;

#pragma mark - 子类实现（瀑布流高度）

/// 在给定列宽下返回 cell 高度；列数、间距可使用 layout 的 default* 或实现 `AFOWaterfallLayoutDelegate` 可选方法覆盖。
- (CGFloat)collectionView:(UICollectionView *)collectionView
                   layout:(UICollectionViewLayout *)layout
   heightForItemAtIndexPath:(NSIndexPath *)indexPath
                itemWidth:(CGFloat)itemWidth;

#pragma mark - 子类可选（刷新）

/// 用户下拉触发；子类覆盖后发起网络请求，结束时调用 `endPullToRefresh`。默认空实现。
- (void)waterfallCollectionViewDidRequestRefresh:(UICollectionView *)collectionView;

@end

NS_ASSUME_NONNULL_END
