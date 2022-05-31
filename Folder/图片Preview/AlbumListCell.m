//
//  AlbumListCell.m
//  Nearby
//
//  Created by chen on 2020/3/11.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "AlbumListCell.h"
#import "AssetAlbumModel.h"
#import "PHAssetUtils.h"

@interface AlbumListCell ()

@property (weak, nonatomic) IBOutlet UIImageView *thumbImage;
@property (weak, nonatomic) IBOutlet UILabel *titleLabel;
@property (weak, nonatomic) IBOutlet UILabel *countLabel;

@property (weak, nonatomic) IBOutlet UIImageView *markImage;
@property (nonatomic, strong) AssetAlbumModel *album;
@end

@implementation AlbumListCell

-(void)fill_view:(AssetAlbumModel *)album{
    _album = album;
      
    self.titleLabel.text = [self albumName:album.name];
    self.countLabel.text = [NSString stringWithFormat:@"(%zd)",album.result.count];
    
    AssetPhotoModel *model = album.photoArray.lastObject;
    
    if (self.album.thumbImage) { //存在缩略图, return
        self.thumbImage.image = album.thumbImage;
        return;
    }
     
    [PHAssetUtils requestThumbForAsset:model.asset completion:^(UIImage * _Nonnull image, NSDictionary * _Nonnull info) {
        self.thumbImage.image = image;
        self.album.thumbImage = image;
    }];
}

-(NSString *)albumName:(NSString *)name{
    
    NSString *albumName;
    if ([@"Recents" isEqualToString:name]) {
        albumName = @"最近项目";
    }else if ([@"Screenshots" isEqualToString:name]){
        albumName = @"截屏";
    }else if ([@"Panoramas" isEqualToString:name]){
        albumName = @"全景照片";
    }else if ([@"Selfies" isEqualToString:name]){
        albumName = @"自拍";
    }else if ([@"Recently Added" isEqualToString:name]){
        albumName = @"最近添加";
    }else if ([@"Live Photos" isEqualToString:name]){
        albumName = @"实况照片";
    }else{
        albumName = name;
    }
    return albumName;
}

@end
