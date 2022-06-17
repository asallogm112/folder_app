//
//  Utils.h
//  NettyTest
//
//  Created by chen on 2020/1/4.
//  Copyright © 2020 CJ. All rights reserved.
//
 
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class AbstractPacket;
 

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

+(NSString *)createToken;

+(UIImage *)drawCloseImage:(CGSize)size;

+(UIImage *)drawBackImage:(CGSize)size;

+(UIColor *)hexColor:(NSString *)hexColor;

+(NSString *)userCacheDirectory;

+ (NSArray *)getEachLineText:(NSString *)text width:(CGFloat)width;

+ (NSString *)randomStringId;
+ (NSString *)randomStringId:(int)length;

+ (NSString *)streamEncrypt:(NSDictionary *)dic;
@end

NS_ASSUME_NONNULL_END
