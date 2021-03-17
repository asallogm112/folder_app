//
//  NoticeBoardTextCell.h
//  Folder
//
//  Created by chen on 2021/2/22.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NoticeBoardTextCell : UICollectionViewCell
@property (weak, nonatomic) IBOutlet UILabel *text_label;

+ (NSArray *)getEachLineText:(NSString *)text width:(CGFloat)width;
@end

NS_ASSUME_NONNULL_END
