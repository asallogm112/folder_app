//
//  NoticeBoardImageCell.h
//  Folder
//
//  Created by chen on 2020/5/8.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NoticeBoardImageCell : UICollectionViewCell

@property (weak, nonatomic) IBOutlet UIImageView *image_view; //for convert rect

-(void)fill_view:(NSDictionary *)dic;

@end

NS_ASSUME_NONNULL_END
