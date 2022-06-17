//
//  Utils.m
//  NettyTest
//
//  Created by chen on 2020/1/4.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "Utils.h"
#import <UIKit/UIKit.h>
#import <CommonCrypto/CommonDigest.h>
#import <CommonCrypto/CommonCryptor.h>
#import <MJExtension.h>
#import "UserEntity.h"
#import "AbstractPacket.h"
#import <CoreText/CoreText.h>

@implementation Utils

//UDID=UUID+timestamp
+(NSString *)getDeviceID{
    
    NSString *deviceID;
    
    NSMutableDictionary *query = [self getQueryDictionary];
    [query addEntriesFromDictionary:@{(id)kSecReturnData:(id)kCFBooleanTrue}];
    
    CFTypeRef data = NULL;
    int getStatus = SecItemCopyMatching((CFDictionaryRef)query, &data);
    
    if (getStatus == errSecSuccess) {
        deviceID = [NSKeyedUnarchiver unarchiveObjectWithData:(__bridge NSData *) data];
    }else{
        
        deviceID = [UIDevice currentDevice].identifierForVendor.UUIDString;
        
        NSDate *nowDate = [NSDate date];
        int timestamp = [nowDate timeIntervalSince1970];
        deviceID = [NSString stringWithFormat:@"%@+%i",deviceID,timestamp];
        
        [query removeObjectForKey:(id)kSecReturnData];
        [query setValue:[NSKeyedArchiver archivedDataWithRootObject:deviceID] forKey:(id)kSecValueData];
        
        SecItemAdd((CFDictionaryRef)query, (__bridge CFTypeRef)deviceID);
    }
    return deviceID;
}

+(NSMutableDictionary *)getQueryDictionary{
    NSMutableDictionary *queryDictionary = [NSMutableDictionary dictionary];
    [queryDictionary addEntriesFromDictionary:@{(id)kSecClass:(id)kSecClassKey}];
    [queryDictionary addEntriesFromDictionary:@{(id)kSecAttrApplicationTag:@"UUID+TIMESTAMP"}];
    [queryDictionary addEntriesFromDictionary:@{(id)kSecAttrAccessible:(id)kSecAttrAccessibleAfterFirstUnlock}];
    [queryDictionary addEntriesFromDictionary:@{(id)kSecMatchLimitOne:(id)kSecMatchLimit}];
    return queryDictionary;
}

+(NSString *)encrypt:(NSString *)text{
    NSData *dataIn = [text dataUsingEncoding:NSUTF8StringEncoding];
    NSData *dataOut = [self doAES:kCCEncrypt dataIn:dataIn];
    
    NSString *encrypted = [dataOut base64EncodedStringWithOptions:NSDataBase64EncodingEndLineWithLineFeed];
    
    return encrypted;
}

+(NSString *)decrypt:(NSString *)text{
     
    NSData *dataIn = [[NSData alloc]initWithBase64EncodedString:text options:NSDataBase64DecodingIgnoreUnknownCharacters];
    
    NSData *dataOut = [self doAES:kCCDecrypt dataIn:dataIn];
    NSString *decrypted = [[NSString alloc]initWithData:dataOut encoding:(NSUTF8StringEncoding)];
    return decrypted;
}

//todo
+(NSString *)decryptWithRSA:(NSString *)text{
    return nil;
}

+(NSData *)doAES:(CCOperation)operation dataIn:(NSData *)dataIn{
    
    NSString *key = @"folder-app-20220604-v1.0";
    key = @"123456789abcdefg";
    
    char keyPtr[kCCKeySizeAES128 + 1] = {0}; //key pointer
    memset(keyPtr, 0, sizeof(keyPtr));
    [key getCString:keyPtr maxLength:sizeof(keyPtr) encoding:NSUTF8StringEncoding];
    
    NSUInteger dataInLength = dataIn.length;
    size_t dataOutSize = dataInLength + kCCBlockSizeAES128;
    void *dataOut = malloc(dataOutSize);
    
    size_t dataOutMoved = 0;
    CCCryptorStatus cryptStatus = CCCrypt(operation,
                                          kCCAlgorithmAES,
                                          kCCOptionPKCS7Padding|kCCOptionECBMode,
                                          keyPtr,
                                          kCCBlockSizeAES128,
                                          NULL,
                                          dataIn.bytes,
                                          dataIn.length,
                                          dataOut,
                                          dataOutSize,
                                          &dataOutMoved);
    if (cryptStatus == kCCSuccess) {
        NSData *resultData = [NSData dataWithBytesNoCopy:dataOut length:dataOutMoved];
        return resultData;
    }
    free(dataOut);
    return nil;
}


+(int)dataToInt:(NSData *)data{
    
    int result = 0;
    Byte byte[4];
    [data getBytes:&byte length:sizeof(int)];
    
    result = ((byte[0] & 0xFF) << 24) | ((byte[1] & 0xFF) << 16) | ((byte[2] & 0xFF) << 8) | ((byte[3] & 0xFF));
    
    return result;
}
 

+(NSData *)intToData:(NSUInteger)length{
    
    Byte byte[4] = {0};
    byte[0] =  (Byte) ((length >> 24) & 0xFF);
    byte[1] =  (Byte) ((length >> 16) & 0xFF);
    byte[2] =  (Byte) ((length >> 8 ) & 0xFF);
    byte[3] =  (Byte) ((length >> 0) & 0xFF);
    NSData *data = [NSData dataWithBytes:byte length:4];
    return data;
}

+(NSData *)encodeToData:(AbstractPacket *)packet{
    
    NSMutableDictionary *json = [packet mj_keyValues];
    [json removeObjectForKey:@"id"];
    [json removeObjectForKey:@"image_local_url"];
    [json removeObjectForKey:@"audio_local_url"];
    [json removeObjectForKey:@"video_local_url"];
    
    if ([packet isKindOfClass:[ChatPacket class]]) {
        
        ChatPacket *pkt = (ChatPacket *)packet;
        
        if (pkt.msg_type != MsgType_Image && pkt.msg_type != MsgType_Video) {
            [json removeObjectForKey:@"image_width"];
            [json removeObjectForKey:@"image_height"];
        }
        if (pkt.msg_type != MsgType_Audio && pkt.msg_type != MsgType_Video) {
            [json removeObjectForKey:@"duration"];
        }
        if (pkt.msg_type != MsgType_Location) {
            [json removeObjectForKey:@"latitude"];
            [json removeObjectForKey:@"longitude"];
        }
    }
    
    
    NSData *data = [NSJSONSerialization dataWithJSONObject:[self removeNullValues:json] options:(NSJSONWritingPrettyPrinted) error:nil];
    return data;
}

+(NSDictionary *)removeNullValues:(NSDictionary *)JSONObject{
    if ([JSONObject isKindOfClass:[NSDictionary class]]) {
        NSMutableDictionary *mutableDictionary = [NSMutableDictionary dictionaryWithDictionary:JSONObject];
            
        for (id <NSCopying> key in [(NSDictionary *)JSONObject allKeys]) {
            id value = (NSDictionary *)JSONObject[key];
            if (!value || [value isEqual:[NSNull null]]) {
                [mutableDictionary removeObjectForKey:key];
            }
        }
        return mutableDictionary;
    }
    return JSONObject;
}


+(NSString *)md5:(NSString *)source{
     
    NSData *data = [source dataUsingEncoding:NSUTF8StringEncoding];
    unsigned char result[CC_MD5_DIGEST_LENGTH];
    CC_MD5(data.bytes, (CC_LONG)data.length, result);
    return [NSString stringWithFormat:
            @"%02x%02x%02x%02x%02x%02x%02x%02x%02x%02x%02x%02x%02x%02x%02x%02x",
            result[0], result[1], result[2], result[3],
            result[4], result[5], result[6], result[7],
            result[8], result[9], result[10], result[11],
            result[12], result[13], result[14], result[15]
            ]; 
}

//aes(timestamp)
+(NSString *)createToken{
    int timestamp = [[NSDate date] timeIntervalSince1970];
    return [Utils encrypt:[NSString stringWithFormat:@"%d",timestamp]];
}

+(UIImage *)drawCloseImage:(CGSize)size{
     
    CGFloat scale = [UIScreen mainScreen].scale;
    UIGraphicsBeginImageContextWithOptions(size, NO, scale);
    UIBezierPath *path = [UIBezierPath bezierPath];
    [path moveToPoint:CGPointMake(0, 0)];
    [path addLineToPoint:CGPointMake(size.width, size.height)];
    [path closePath];
    [path moveToPoint:CGPointMake(size.width, 0)];
    [path addLineToPoint:CGPointMake(0, size.height)];
    [path closePath];
    path.lineWidth = 1.5f;
    path.lineCapStyle = kCGLineCapRound;
 
    CGContextSetStrokeColorWithColor(UIGraphicsGetCurrentContext(), [UIColor blackColor].CGColor);
    [path stroke];
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}

+(UIImage *)drawBackImage:(CGSize)size{
     
    CGFloat scale = [UIScreen mainScreen].scale;
    UIGraphicsBeginImageContextWithOptions(size, NO, scale);
    UIBezierPath *path = [UIBezierPath bezierPath];
    [path moveToPoint:CGPointMake(size.width*0.75, 0)];
    [path addLineToPoint:CGPointMake(size.width*0.2, size.height/2)];
    [path moveToPoint:CGPointMake(size.width*0.2, size.height/2)];
    [path addLineToPoint:CGPointMake(size.width*0.75, size.height)];
    [path closePath];
    path.lineWidth = 1.5f;
    path.lineCapStyle = kCGLineCapRound;
    path.lineJoinStyle = kCGLineJoinRound;

    CGContextSetStrokeColorWithColor(UIGraphicsGetCurrentContext(), [UIColor blackColor].CGColor);
    [path stroke];
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}

+(UIColor *)hexColor:(NSString *)hexColor{
    hexColor = [[hexColor stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] uppercaseString];

    if (hexColor.length < 6) {
        return [UIColor clearColor];
    }
    
    NSString *cString = hexColor;
    if ([hexColor hasPrefix:@"#"]) {
        cString = [hexColor substringFromIndex:1];
    }else if ([hexColor hasPrefix:@"0x"]){
        cString = [hexColor substringFromIndex:2];
    }else if ([hexColor hasPrefix:@"0X"]){
        cString = [hexColor substringFromIndex:2];
    }
    if (cString.length < 6) {
        return [UIColor clearColor];
    }
    
    NSRange range;
    range.location = 0;
    range.length = 2;
    //R、G、B
    NSString *rString = [cString substringWithRange:range];
    range.location = 2;
    NSString *gString = [cString substringWithRange:range];
    range.location = 4;
    NSString *bString = [cString substringWithRange:range];

    unsigned int r, g, b;
    [[NSScanner scannerWithString:rString] scanHexInt:&r];
    [[NSScanner scannerWithString:gString] scanHexInt:&g];
    [[NSScanner scannerWithString:bString] scanHexInt:&b];
    
    return [UIColor colorWithRed:(r / 255.0f) green:(g / 255.0f) blue:(b / 255.0f) alpha:1.0f];
}

+(NSString *)userCacheDirectory{
    NSString *directory= NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
    
//    directory = [directory stringByAppendingPathComponent:[Utils md5:UserEntity.sharedUser.user_id]];
    if ([[NSFileManager defaultManager] fileExistsAtPath:directory] == NO) {
        [[NSFileManager defaultManager] createDirectoryAtPath:directory withIntermediateDirectories:YES attributes:nil error:nil];
    }
    return directory;
}

+ (NSArray *)getEachLineText:(NSString *)text width:(CGFloat)width{
    
    UIFont *font = [UIFont systemFontOfSize:16];
    
    NSMutableAttributedString *attrText = [[NSMutableAttributedString alloc] initWithString:text];
    [attrText addAttribute:NSFontAttributeName value:font range:NSMakeRange(0, text.length)];

    CTFramesetterRef ctSetter = CTFramesetterCreateWithAttributedString((CFTypeRef)attrText);
    
    CGRect rect = CGRectMake(0, 0, width, MAXFLOAT);
    CGPathRef cgPath = CGPathCreateWithRect(rect, NULL);
     
    CTFrameRef ctFrame = CTFramesetterCreateFrame(ctSetter, CFRangeMake(0, text.length), cgPath, NULL);
    
    NSMutableArray *each_line_array = [NSMutableArray new];
    CFArrayRef ctLines = CTFrameGetLines(ctFrame);
    
    for (int i = 0; i < CFArrayGetCount(ctLines); i ++) {
        CTLineRef ctLine = CFArrayGetValueAtIndex(ctLines, i);
        
        CFRange range = CTLineGetStringRange(ctLine);
        
        NSString *subText = [text substringWithRange:NSMakeRange(range.location, range.length)];
        
        [each_line_array addObject:subText];
    }
    return each_line_array;
}

+ (NSString *)randomStringId{
    
    return [self randomStringId:20];
}

+ (NSString *)randomStringId:(int)length{
    
    NSString *randomString = @"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ12345678909876543210";
    
    NSMutableString *result = [NSMutableString stringWithCapacity:length];
    
    for (int i = 0; i < length; i++) {
        
        uint32_t upper_bound = (uint32_t)randomString.length;
        uint32_t index = arc4random_uniform(upper_bound);
        unichar c = [randomString characterAtIndex:index];
        NSString *substring = [NSString stringWithFormat:@"%c", c];
        [result appendString:substring];
    }
    
    return result;
}

+(NSString *)streamEncrypt:(NSDictionary *)dic{
    
    NSString *ts = [NSString stringWithFormat:@"%.0f",[[NSDate new] timeIntervalSince1970]];
    NSString *nonce = [Utils randomStringId];
    NSString *all_params = [NSString stringWithFormat:@"ts=%@&nonce=%@&user_id=%@",ts,nonce,UserEntity.sharedUser.user_id];
    NSString *token = [Utils encrypt:all_params];
    token = [token stringByReplacingOccurrencesOfString:@"/" withString:@"0_0"];
    
    NSString *host = dic[@"host"];
    NSString *app = dic[@"app"];
    NSString *stream = dic[@"stream"];
    
    NSString *tcUrl = [NSString stringWithFormat:@"%@/%@",host,app];
    tcUrl = [tcUrl stringByAppendingFormat:@"?ts=%@&nonce=%@&token=%@/%@",ts,nonce,token,stream];
    return tcUrl;
}
@end
