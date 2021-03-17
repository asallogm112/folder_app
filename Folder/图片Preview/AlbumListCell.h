//
//  AlbumListCell.h
//  Nearby
//
//  Created by chen on 2020/3/11.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
@class AssetAlbumModel;

NS_ASSUME_NONNULL_BEGIN

@interface AlbumListCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *thumbImage;
@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UILabel *countLabel;

@property (weak, nonatomic) IBOutlet UIImageView *markImage;
@property (nonatomic, strong) AssetAlbumModel *album;

@end

NS_ASSUME_NONNULL_END
