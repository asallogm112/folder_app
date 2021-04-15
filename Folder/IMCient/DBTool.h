//
//  DBTool.h
//  NettyTest
//
//  Created by chen on 2020/2/4.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
 
FOUNDATION_EXTERN const NSUInteger kChatPageSize;

NS_ASSUME_NONNULL_BEGIN
@class ChatMsgPacket;
@class ReceiptPacket;
@class ChatSession;

@interface DBTool : NSObject
 
+(void)insertMsg:(ChatMsgPacket *)msg; 
+(void)insertOrUpdateSession:(ChatSession *)msg;
+(void)updateMsgStatus:(ReceiptPacket *)receipt;
+(NSMutableDictionary *)allSessions;
+(NSArray *)msgFrom_id:(int)_id dui_fang_id:(NSString *)dui_fang_id;
+(ChatSession *)latest_session:(NSString *)sender_id;
+(int)all_unread_count;
+(void)mark_all_as_read:(NSString *)dui_fang_id;

+(void)clearSessionHistoryWithSender_id:(NSString *)sender_id receiver_id:(NSString *)receiver_id;
+(void)clearAllHistory;

+(void)deleteSessionWithSender_id:(NSString *)sender_id receiver_id:(NSString *)receiver_id;
+(void)deleteAllSessions;

-(instancetype)init NS_UNAVAILABLE;
+(instancetype)new  NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
