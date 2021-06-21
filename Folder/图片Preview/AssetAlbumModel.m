//
//  AssetAlbumModel.m
//  Folder
//
//  Created by chen on 2020/6/14.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "AssetAlbumModel.h"

@implementation AssetAlbumModel

- (void)setResult:(PHFetchResult *)result{
    _result = result;
    
    NSMutableArray *array=[NSMutableArray arrayWithCapacity:result.count];
    [result enumerateObjectsUsingBlock:^(PHAsset *asset, NSUInteger idx, BOOL * _Nonnull stop) {
       
        AssetPhotoModel *photo = [[AssetPhotoModel alloc]init];
        photo.asset = asset;
        [array addObject:photo];
    }];
    self.assetArray = array;
}

@end


@implementation AssetPhotoModel

@end

