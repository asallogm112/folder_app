//
//  EditStickerController.h
//  Folder
//
//  Created by chen on 2020/5/15.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface EditStickerController : UIViewController

@property (nonatomic, copy) void(^callback)(NSString *sticker);

@end

NS_ASSUME_NONNULL_END
