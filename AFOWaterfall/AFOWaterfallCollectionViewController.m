//
//  AFOWaterfallCollectionViewController.m
//  AFOWaterfall
//

#import "AFOWaterfallCollectionViewController.h"

@interface AFOWaterfallCollectionViewController ()
@property (nonatomic, strong, readwrite) AFOWaterfallFlowLayout *waterfallLayout;
@property (nonatomic, strong, readwrite) UICollectionView *collectionView;
@property (nonatomic, strong, readwrite) UIRefreshControl *pullToRefreshControl;
@end

@implementation AFOWaterfallCollectionViewController

- (void)loadView {
    [super loadView];
    self.view = [[UIView alloc] init];
    self.view.backgroundColor = [UIColor systemBackgroundColor];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    _pullToRefreshEnabled = YES;

    _waterfallLayout = [[AFOWaterfallFlowLayout alloc] init];
    _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:self.waterfallLayout];
    self.collectionView.backgroundColor = [UIColor systemBackgroundColor];
    self.collectionView.alwaysBounceVertical = YES;
    self.collectionView.dataSource = self;
    self.collectionView.delegate = self;
    [self.view addSubview:self.collectionView];

    _pullToRefreshControl = [[UIRefreshControl alloc] init];
    [self.pullToRefreshControl addTarget:self action:@selector(afo_onRefreshTriggered) forControlEvents:UIControlEventValueChanged];
    [self afo_updateRefreshControlAttachment];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.collectionView.frame = self.view.bounds;
}

- (void)setPullToRefreshEnabled:(BOOL)pullToRefreshEnabled {
    if (_pullToRefreshEnabled == pullToRefreshEnabled) {
        return;
    }
    _pullToRefreshEnabled = pullToRefreshEnabled;
    [self afo_updateRefreshControlAttachment];
}

- (void)afo_updateRefreshControlAttachment {
    if (self.pullToRefreshEnabled) {
        self.collectionView.refreshControl = self.pullToRefreshControl;
    } else {
        self.collectionView.refreshControl = nil;
    }
}

- (void)afo_onRefreshTriggered {
    [self waterfallCollectionViewDidRequestRefresh:self.collectionView];
}

- (void)endPullToRefresh {
    if (self.pullToRefreshControl.isRefreshing) {
        [self.pullToRefreshControl endRefreshing];
    }
}

- (void)reloadWaterfall {
    [self.waterfallLayout invalidateLayout];
    [self.collectionView reloadData];
}

#pragma mark - Subclass overrides

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return 0;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    [NSException raise:NSInternalInconsistencyException format:@"Subclass must implement cellForItemAtIndexPath:"];
    return [[UICollectionViewCell alloc] init];
}

- (CGFloat)collectionView:(UICollectionView *)collectionView
                   layout:(UICollectionViewLayout *)layout
   heightForItemAtIndexPath:(NSIndexPath *)indexPath
                itemWidth:(CGFloat)itemWidth {
    return 100.0;
}

- (void)waterfallCollectionViewDidRequestRefresh:(UICollectionView *)collectionView {
}

@end
