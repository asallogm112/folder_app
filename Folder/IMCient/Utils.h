//
//  Utils.h
//  NettyTest
//
//  Created by chen on 2020/1/4.
//  Copyright © 2020 CJ. All rights reserved.
//
 
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "AbstractPacket.h"

NS_ASSUME_NONNULL_BEGIN
 

@interface Utils : NSObject

//universal device identifier //UDID=UUID+timestamp
+(NSString *)getDeviceID;

+(NSString *)encrypt:(NSString *)text;

+(NSString *)decrypt:(NSString *)text;

+(NSString *)decryptWithRSA:(NSString *)text;

+(NSData *)encodeToData:(AbstractPacket *)packet;
  
+(NSDictionary *)removeNullValues:(NSDictionary *)JSONObject;

+(int)dataToInt:(NSData *)data;
  
+(NSData *)intToData:(NSUInteger)length;

+(NSString *)md5:(NSString *)source;

+(NSString *)token;

+(UIImage *)drawCloseImage:(CGSize)size;

+(UIImage *)drawBackImage:(CGSize)size;

+(UIColor *)hexColor:(NSString *)hexColor;

+(NSString *)userCacheDirectory;

@end

NS_ASSUME_NONNULL_END
