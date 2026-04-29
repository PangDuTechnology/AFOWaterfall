//
//  AFOWaterfallFlowLayout.m
//  AFOWaterfall
//

#import "AFOWaterfallFlowLayout.h"

@interface AFOWaterfallFlowLayout ()
@property (nonatomic, strong) NSMutableArray<NSMutableArray<UICollectionViewLayoutAttributes *> *> *sectionItemAttributes;
@property (nonatomic, assign) CGSize contentSizeValue;
@end

@implementation AFOWaterfallFlowLayout

- (instancetype)init {
    self = [super init];
    if (self) {
        [self afo_commonInit];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) {
        [self afo_commonInit];
    }
    return self;
}

- (void)afo_commonInit {
    _defaultColumnCount = 2;
    _defaultColumnSpacing = 8.0;
    _defaultLineSpacing = 8.0;
    _defaultSectionInset = UIEdgeInsetsMake(8.0, 8.0, 8.0, 8.0);
    _sectionItemAttributes = [NSMutableArray array];
}

- (id<AFOWaterfallLayoutDelegate>)afo_delegate {
    id d = self.collectionView.delegate;
    if ([d conformsToProtocol:@protocol(AFOWaterfallLayoutDelegate)]) {
        return (id<AFOWaterfallLayoutDelegate>)d;
    }
    return nil;
}

- (NSInteger)afo_columnCountForSection:(NSInteger)section {
    id<AFOWaterfallLayoutDelegate> del = [self afo_delegate];
    if ([del respondsToSelector:@selector(collectionView:layout:columnCountForSection:)]) {
        NSInteger c = [del collectionView:self.collectionView layout:self columnCountForSection:section];
        return MAX(1, c);
    }
    return MAX(1, self.defaultColumnCount);
}

- (CGFloat)afo_columnSpacingForSection:(NSInteger)section {
    id<AFOWaterfallLayoutDelegate> del = [self afo_delegate];
    if ([del respondsToSelector:@selector(collectionView:layout:minimumColumnSpacingForSectionAtIndex:)]) {
        return [del collectionView:self.collectionView layout:self minimumColumnSpacingForSectionAtIndex:section];
    }
    return self.defaultColumnSpacing;
}

- (CGFloat)afo_lineSpacingForSection:(NSInteger)section {
    id<AFOWaterfallLayoutDelegate> del = [self afo_delegate];
    if ([del respondsToSelector:@selector(collectionView:layout:minimumInteritemSpacingForSectionAtIndex:)]) {
        return [del collectionView:self.collectionView layout:self minimumInteritemSpacingForSectionAtIndex:section];
    }
    return self.defaultLineSpacing;
}

- (UIEdgeInsets)afo_insetForSection:(NSInteger)section {
    id<AFOWaterfallLayoutDelegate> del = [self afo_delegate];
    if ([del respondsToSelector:@selector(collectionView:layout:insetForSectionAtIndex:)]) {
        return [del collectionView:self.collectionView layout:self insetForSectionAtIndex:section];
    }
    return self.defaultSectionInset;
}

- (CGFloat)afo_heightForItemAtIndexPath:(NSIndexPath *)indexPath itemWidth:(CGFloat)itemWidth {
    id<AFOWaterfallLayoutDelegate> del = [self afo_delegate];
    NSAssert(del != nil, @"collectionView.delegate must conform to AFOWaterfallLayoutDelegate");
    return [del collectionView:self.collectionView layout:self heightForItemAtIndexPath:indexPath itemWidth:itemWidth];
}

- (NSInteger)afo_numberOfSectionsForDataSource:(id<UICollectionViewDataSource>)dataSource {
    if ([dataSource respondsToSelector:@selector(numberOfSectionsInCollectionView:)]) {
        return [dataSource numberOfSectionsInCollectionView:self.collectionView];
    }
    return 1;
}

- (void)prepareLayout {
    [super prepareLayout];

    [self.sectionItemAttributes removeAllObjects];

    id<UICollectionViewDataSource> dataSource = self.collectionView.dataSource;
    if (!dataSource) {
        self.contentSizeValue = CGSizeZero;
        return;
    }

    CGFloat collectionWidth = CGRectGetWidth(self.collectionView.bounds);
    if (collectionWidth <= 0) {
        self.contentSizeValue = CGSizeZero;
        return;
    }

    CGFloat sectionOriginY = 0.0;
    NSInteger numberOfSections = [self afo_numberOfSectionsForDataSource:dataSource];

    for (NSInteger section = 0; section < numberOfSections; section++) {
        UIEdgeInsets inset = [self afo_insetForSection:section];
        NSInteger columnCount = [self afo_columnCountForSection:section];
        CGFloat columnSpacing = [self afo_columnSpacingForSection:section];
        CGFloat lineSpacing = [self afo_lineSpacingForSection:section];

        CGFloat usableWidth = collectionWidth - inset.left - inset.right - columnSpacing * (columnCount - 1);
        CGFloat itemWidth = MAX(0.0, usableWidth / (CGFloat)columnCount);

        NSMutableArray<NSNumber *> *columnHeights = [NSMutableArray arrayWithCapacity:(NSUInteger)columnCount];
        for (NSInteger i = 0; i < columnCount; i++) {
            [columnHeights addObject:@(sectionOriginY + inset.top)];
        }

        NSMutableArray<UICollectionViewLayoutAttributes *> *items = [NSMutableArray array];
        NSInteger itemCount = [dataSource collectionView:self.collectionView numberOfItemsInSection:section];

        for (NSInteger item = 0; item < itemCount; item++) {
            NSIndexPath *indexPath = [NSIndexPath indexPathForItem:item inSection:section];

            NSInteger shortest = 0;
            CGFloat shortestH = [columnHeights[0] doubleValue];
            for (NSInteger c = 1; c < columnCount; c++) {
                CGFloat h = [columnHeights[c] doubleValue];
                if (h < shortestH) {
                    shortestH = h;
                    shortest = c;
                }
            }

            CGFloat x = inset.left + shortest * (itemWidth + columnSpacing);
            CGFloat y = [columnHeights[shortest] doubleValue];
            if (y > sectionOriginY + inset.top + 1.0e-4) {
                y += lineSpacing;
            }

            CGFloat itemH = [self afo_heightForItemAtIndexPath:indexPath itemWidth:itemWidth];
            CGRect frame = CGRectMake(x, y, itemWidth, itemH);

            UICollectionViewLayoutAttributes *attr = [UICollectionViewLayoutAttributes layoutAttributesForCellWithIndexPath:indexPath];
            attr.frame = frame;
            [items addObject:attr];

            columnHeights[shortest] = @(CGRectGetMaxY(frame));
        }

        CGFloat sectionBottom = sectionOriginY + inset.top;
        for (NSNumber *n in columnHeights) {
            sectionBottom = MAX(sectionBottom, [n doubleValue]);
        }
        sectionBottom += inset.bottom;
        sectionOriginY = sectionBottom;

        [self.sectionItemAttributes addObject:items];
    }

    self.contentSizeValue = CGSizeMake(collectionWidth, sectionOriginY);
}

- (CGSize)collectionViewContentSize {
    return self.contentSizeValue;
}

- (NSArray<UICollectionViewLayoutAttributes *> *)layoutAttributesForElementsInRect:(CGRect)rect {
    NSMutableArray<UICollectionViewLayoutAttributes *> *result = [NSMutableArray array];
    for (NSArray<UICollectionViewLayoutAttributes *> *items in self.sectionItemAttributes) {
        for (UICollectionViewLayoutAttributes *attr in items) {
            if (CGRectIntersectsRect(rect, attr.frame)) {
                [result addObject:attr];
            }
        }
    }
    return result;
}

- (UICollectionViewLayoutAttributes *)layoutAttributesForItemAtIndexPath:(NSIndexPath *)indexPath {
    if ((NSUInteger)indexPath.section >= self.sectionItemAttributes.count) {
        return nil;
    }
    NSArray *items = self.sectionItemAttributes[(NSUInteger)indexPath.section];
    if ((NSUInteger)indexPath.item >= items.count) {
        return nil;
    }
    return items[(NSUInteger)indexPath.item];
}

- (BOOL)shouldInvalidateLayoutForBoundsChange:(CGRect)newBounds {
    CGSize old = self.collectionView.bounds.size;
    return !CGSizeEqualToSize(old, newBounds.size);
}

@end
