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
@class BasePacket;
@class ChatPacket;
@class ReceiptPacket;
@class ChatSession;

@interface DBTool : NSObject
 
+(void)insertMsg:(ChatPacket *)msg; 
+(void)updateSession:(ChatSession *)msg;

+(void)updateMsgStatus:(ReceiptPacket *)receipt;
+(NSMutableArray *)allSessions;

+(NSArray *)msgListFrom_id:(int)cursor_id dui_fang_id:(NSString *)dui_fang_id;
+(ChatSession *)chat_session_with:(NSString *)sender_id;

+(int)all_session_unread_count;
+(void)mark_all_session_as_read;
+(void)mark_session_as_read:(ChatSession *)session;

+(void)clearSession:(ChatSession *)session;
+(void)session_stick_to_top:(ChatSession *)session;
+(void)deleteSession:(ChatSession *)session;
+(void)deleteAllSessions;

+(void)clearAllHistory;

-(instancetype)init NS_UNAVAILABLE;
+(instancetype)new  NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
