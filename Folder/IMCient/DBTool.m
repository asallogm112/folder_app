//
//  DBTool.m
//  NettyTest
//
//  Created by chen on 2020/2/4.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "DBTool.h"
#import "BasePacket.h"
#import "UserEntity.h"
#import <FMDB.h>
#import <MJExtension.h>
#import <objc/message.h>
#import "ChatSession.h"

#define SQL_STRING(text)  @#text

const NSUInteger kChatPageSize = 16;
static FMDatabase *_db;

@interface DBTool ()

@end

@implementation DBTool

+ (void)load{
    
    NSString *path = [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject] stringByAppendingPathComponent:@"offline_db.sqlite"];
    NSLog(@"=== ==  sqlite path: %@ --- : ",path);
    
    FMDatabase *db = [FMDatabase databaseWithPath:path];
    _db = db;
    
    if ([_db open]) {
        [self create_tables];
    }
}

+(void)clearAllHistory{
    NSString *sql_msg = @"delete from tb_msg_list";
    NSString *sql_session = @"delete from tb_session_list";
    
    [_db executeStatements:sql_msg];
    [_db executeStatements:sql_session];
}

+(void)session_stick_to_top:(ChatSession *)session{
    
    NSString *other_id = get_duifang_id(session.sender_id, session.receiver_id);
    
    NSString *sql;
    
    if (session.sticky_on_top) {
        sql = [NSString stringWithFormat:@"update tb_session_list set _sticky_on_top = 0 where _sender_id = %@ or _receiver_id = %@ ", other_id, other_id];
    }else{
        sql = [NSString stringWithFormat:@"update tb_session_list set _sticky_on_top = 1 where _sender_id = %@ or _receiver_id = %@ ", other_id, other_id];
    }
    [_db executeUpdate:sql];
}

+(void)deleteSession:(ChatSession *)session{
    
    NSString *other_id = get_duifang_id(session.sender_id, session.receiver_id);

    NSString *session_sql = [NSString stringWithFormat:@"delete from tb_session_list where _sender_id = %@ or _receiver_id = %@", other_id, other_id];
    
    NSString *msg_sql = [NSString stringWithFormat:@"delete from tb_msg_list where _sender_id = %@ or _receiver_id = %@",other_id, other_id];
    
    [_db executeUpdate:session_sql];
    [_db executeUpdate:msg_sql];
}

+(void)deleteAllSessions{
    
    NSString *session_sql = @"delete from tb_session_list where id > 0";
    NSString *msg_sql = @"delete from tb_msg_list where id > 0";
    
    [_db executeUpdate:session_sql];
    [_db executeUpdate:msg_sql];
}

+(int)all_session_unread_count{ //根据 _receiver_id = me , 排除自己发的 && msg_status < MsgStatus_Read
    
    NSString *sql = [NSString stringWithFormat:@"select count(_id) from tb_msg_list where _msg_status <= %d and _msg_type <= %d and _receiver_id = %@", MsgStatus_Received, MsgType_RedEnvelope, UserEntity.sharedUser.user_id];
    
    FMResultSet *result_set = [_db executeQuery:sql];
    if (result_set.next) {
        return [result_set intForColumnIndex:0];
    }
    return 0;
}

+(void)mark_all_session_as_read{ //exclude audio, 点击才为已读 (and _id > 0, removed at 22-04-15)
    
    NSString *sql = [NSString stringWithFormat:@"update tb_msg_list set _msg_status = %d where _msg_type != %d and _receiver_id = %@", MsgStatus_Read, MsgType_Audio,UserEntity.sharedUser.user_id];
    [_db executeUpdate:sql];
}

+(void)mark_session_as_read:(ChatSession *)session{
    
    NSString *other_id = get_duifang_id(session.sender_id, session.receiver_id);

    NSString *sql = [NSString stringWithFormat:@"update tb_msg_list set _msg_status = %d where _msg_type != %d and _sender_id = %@", MsgStatus_Read, MsgType_Audio, other_id];
    [_db executeUpdate:sql];
}

+(void)insertMsg:(ChatPacket *)msg {
    
    NSMutableString *insertSql = [NSMutableString stringWithString:@"replace into tb_msg_list ("];
    
    NSMutableDictionary *keyValues = msg.mj_keyValues;
    [keyValues removeObjectForKey:@"token"];
    [keyValues removeObjectForKey:@"id"];

    NSArray *keys = keyValues.allKeys;
    
    for (int i = 0; i < keys.count; i++) {
        NSString *key = keys[i];
        [insertSql appendFormat:@" _%@ ",key];
        if (i == keys.count - 1) { //拼接完成
            [insertSql appendString:@") values ("];
        }else{
            [insertSql appendString:@","];
        }
    }
    
    for (int i = 0; i < keys.count; i++) {
        [insertSql appendString:@" ? "];
        if (i == keys.count - 1) {//拼接完成
            [insertSql appendString:@")"];
        }else{
            [insertSql appendString:@","];
        }
    }
    [_db executeUpdate:insertSql withArgumentsInArray:keyValues.allValues];
}

+(void)updateSession:(ChatSession *)session{
        
    NSString *other_id = get_duifang_id(session.sender_id, session.receiver_id);

    NSString *session_sql = [NSString stringWithFormat:@"delete from tb_session_list where _sender_id = %@ or _receiver_id = %@", other_id, other_id];
    [_db executeUpdate:session_sql];
    
    NSMutableString *insertSql = [NSMutableString stringWithString:@"insert into tb_session_list ("];
    
    NSMutableDictionary *keyValues = session.mj_keyValues;
    [keyValues removeObjectForKey:@"token"];
    
    NSArray *keys = keyValues.allKeys;
    
    for (int i = 0; i < keys.count; i++) {
        NSString *key = keys[i];
        [insertSql appendFormat:@" _%@ ",key];
        if (i == keys.count - 1) { //拼接完成
            [insertSql appendString:@") values ("];
        }else{
            [insertSql appendString:@","];
        }
    }
    
    for (int i = 0; i < keys.count; i++) {
        [insertSql appendString:@" ? "];
        if (i == keys.count - 1) {//拼接完成
            [insertSql appendString:@")"];
        }else{
            [insertSql appendString:@","];
        }
    }

    [_db executeUpdate:insertSql withArgumentsInArray:keyValues.allValues];
}

+(ChatSession *)chat_session_with:(NSString *)dui_fang_id { //session 最后一个对话内容, 用于是否 加 time cell
    
    NSString *querySql = [NSString stringWithFormat:@"select * from tb_session_list where _sender_id = %@ or _receiver_id = %@ limit 1", dui_fang_id, dui_fang_id];
     
    FMResultSet *set = [_db executeQuery:querySql];
    NSMutableDictionary *tempDic = [NSMutableDictionary new];
    
    if (set.next) {
        for (int i = 0; i < [set columnCount]; i++) {
            
            id value = [set objectForColumnIndex:i];
            NSString *key = [[set columnNameForIndex:i] stringByReplacingCharactersInRange:NSMakeRange(0, 1) withString:@""];
            [tempDic setValue:value forKey:key]; //反射成实体类 , 要把 _ 去掉 (eg:_msg_id : msg_id)
        }
    }
    ChatSession *session = [ChatSession mj_objectWithKeyValues:tempDic];
    return session;
}

+(NSMutableArray *)allSessions{
    
    NSString *querySql = @"select * from tb_session_list order by _sticky_on_top desc , _sort_weight desc , _create_timestamp desc";
    
    FMResultSet *set = [_db executeQuery:querySql];
    
    NSMutableArray *tempArray = [NSMutableArray new];
    
    while (set.next) {
        NSMutableDictionary *tempDic = [NSMutableDictionary new];
        for (int i = 0; i < [set columnCount]; i++) {
            
            NSString *key = [[set columnNameForIndex:i] stringByReplacingCharactersInRange:NSMakeRange(0, 1) withString:@""];
            [tempDic setValue:[set objectForColumnIndex:i] forKey:key];
        }
        [tempArray addObject:tempDic];
    }
    
    [set close];
    
    NSMutableArray *all_sessions = [ChatSession mj_objectArrayWithKeyValuesArray:tempArray];
    
    for (ChatSession *session in all_sessions) { // session key : dui_fang_id
        
        NSString *other_id = get_duifang_id(session.sender_id, session.receiver_id);
        session.unread_count = [self session_unread_count:other_id];
    }
    return all_sessions;
}

+(int)session_unread_count:(NSString *)dui_fang_id{ //sender_id = 对方_id
    
    NSString *sql = [NSString stringWithFormat:@"select count(_id) from tb_msg_list where _msg_status <= %d and _sender_id = %@ and _msg_type < %d", MsgStatus_Received, dui_fang_id, MsgType_Time];
    
    FMResultSet *result_set = [_db executeQuery:sql];
    if (result_set.next) {
        int session_unread_count = [result_set intForColumnIndex:0];
        return session_unread_count;
    }
    return 0;
}
  
+(NSArray *)msgListFrom_id:(int)cursor_id dui_fang_id:(NSString *)dui_fang_id{ //一定要传递 对方的 id
    
    //where (_sender_id = %@ or _receiver_id = %@) and _id < 最上方 id ,因为存在新增数据
    NSString *querySql = [NSString stringWithFormat:@"select * from tb_msg_list where _receiver_id = %@ or _sender_id = %@ and _id < %@ order by _id desc limit 0, %@", dui_fang_id, dui_fang_id, @(cursor_id), @(kChatPageSize)]; //limit 0 , 16 ; _id < cursor_id 因为存在新增数据
    
    FMResultSet *set = [_db executeQuery:querySql];
    
    NSMutableArray *msg_array = [NSMutableArray new];
    
    while (set.next) {
        NSMutableDictionary *tempDic=[NSMutableDictionary new];
        for (int i = 0; i < [set columnCount]; i++) {
            
            //反射成实体类 , 要把 所有 '_' 前缀 替换为 ''
            NSString *key = [[set columnNameForIndex:i] stringByReplacingCharactersInRange:NSMakeRange(0, 1) withString:@""];
            [tempDic setValue:[set objectForColumnIndex:i] forKey:key];
        }
        
        if ([tempDic[@"msg_type"] intValue] == MsgType_Text) {
            
            ChatPacket_Text *msg = [ChatPacket_Text mj_objectWithKeyValues:tempDic];
            [msg_array addObject:msg];
            
        }else if ([tempDic[@"msg_type"] intValue] == MsgType_Audio) {
            
            ChatPacket_Audio *msg = [ChatPacket_Audio mj_objectWithKeyValues:tempDic];
            [msg_array addObject:msg];
            
        }else if ([tempDic[@"msg_type"] intValue] == MsgType_Image) {
            
            ChatPacket_Image *msg = [ChatPacket_Image mj_objectWithKeyValues:tempDic];
            [msg_array addObject:msg];
            
        }else if ([tempDic[@"msg_type"] intValue] == MsgType_Video) {
            
            ChatPacket_Video *msg = [ChatPacket_Video mj_objectWithKeyValues:tempDic];
            [msg_array addObject:msg];
            
        }else if ([tempDic[@"msg_type"] intValue] == MsgType_Location) {
            
            ChatPacket_Location *msg = [ChatPacket_Location mj_objectWithKeyValues:tempDic];
            [msg_array addObject:msg];
        }
    }
    [set close];
    
    if (msg_array.count == 0) {
        return msg_array;
    }
    
    ChatPacket *top_msg = msg_array.lastObject;
    if (top_msg.msg_type != MsgType_Time) { //如果第一条不是time cell , 动态拼接一个
        ChatPacket *time_msg = [[ChatPacket alloc]init];
        time_msg.msg_type = MsgType_Time;
        time_msg.create_timestamp = top_msg.create_timestamp;
        [msg_array addObject:time_msg];
    }
    
    ChatPacket *last_msg = msg_array.firstObject; //最下面一条 (reverse)
    if (last_msg.msg_type == MsgType_Time) { //如果是time cell ,remove
        [msg_array removeObject:last_msg];
    }
    
    for (ChatPacket *msg in msg_array) {
        if (msg.msg_status == MsgStatus_Sending) {
            msg.msg_status = MsgStatus_Failed;
        }
    }
    return msg_array;
}
 
+(void)updateMsgStatus:(ReceiptPacket *)receipt{
    
    NSString *other_id = get_duifang_id(receipt.sender_id, receipt.receiver_id);
    NSString *msgSql = [NSString stringWithFormat:@"update tb_msg_list set _msg_status = %d where _msg_id = %d and _sender_id = %@ or _receiver_id = %@",receipt.msg_status, receipt.msg_id, other_id, other_id];
    
    NSString *sessionSql = [NSString stringWithFormat:@"update tb_session_list set _msg_status = %d where _msg_id = %d and _sender_id = %@ or _receiver_id = %@",receipt.msg_status,receipt.msg_id, other_id, other_id];
    
    [_db executeUpdate:msgSql];
    [_db executeUpdate:sessionSql];
}

+(void)clearSession:(ChatSession *)session{
    
    NSString *other_id =  get_duifang_id(session.sender_id, session.receiver_id);
    NSString *chat_sql = [NSString stringWithFormat:@"delete from tb_msg_list where _sender_id = %@ or _receiver_id = %@ ",other_id, other_id];
    [_db executeUpdate:chat_sql];
    
    NSString *session_sql = [NSString stringWithFormat:@"update tb_session_list set _text = '' , _msg_type = %d where _sender_id = %@ or _receiver_id = %@ ", MsgType_Text, other_id, other_id];
    [_db executeUpdate:session_sql];
}

+(void)create_tables{
    if([_db tableExists:@"tb_msg_list"] == NO){
        NSString *sql = SQL_STRING(CREATE TABLE tb_msg_list (
                                      _id               INTEGER PRIMARY KEY AUTOINCREMENT,
                                      _msg_id           INTEGER UNIQUE,
                                      _msg_type         INTEGER,
                                      _msg_status       INTEGER,
                                      _packet_type      INTEGER,
                                      _create_timestamp INTEGER,
                                      _sender_id        VARCHAR,
                                      _sender_name      VARCHAR,
                                      _sender_avatar    VARCHAR,
                                      _receiver_id      VARCHAR,
                                      _receiver_name    VARCHAR,
                                      _receiver_avatar  VARCHAR,
                                      _text             VARCHAR,
                                      _image_url        VARCHAR,
                                      _image_width      INTEGER,
                                      _image_height     INTEGER,
                                      _duration         INTEGER,
                                      _audio_url        VARCHAR,
                                      _video_url        VARCHAR,
                                      _name             VARCHAR,
                                      _address          VARCHAR,
                                      _latitude         DOUBLE,
                                      _longitude        DOUBLE,
                                      _image_local_url  VARCHAR,
                                      _audio_local_url  VARCHAR,
                                      _video_local_url  VARCHAR,
                                      _goods_id         VARCHAR
                                      ););
        [_db executeUpdate:sql];
    }
    if([_db tableExists:@"tb_session_list"] == NO){
        
        NSString *sql = SQL_STRING(CREATE TABLE tb_session_list (
                                          _id               INTEGER PRIMARY KEY AUTOINCREMENT,
                                          _msg_id           INTEGER,
                                          _msg_type         INTEGER,
                                          _msg_status       INTEGER,
                                          _packet_type      INTEGER,
                                          _create_timestamp INTEGER,
                                          _sender_id        VARCHAR,
                                          _sender_name      VARCHAR,
                                          _sender_avatar    VARCHAR,
                                          _receiver_id      VARCHAR,
                                          _receiver_name    VARCHAR,
                                          _receiver_avatar  VARCHAR,
                                          _text             VARCHAR,
                                          _sticky_on_top    INTEGER,
                                          _sort_weight      INTEGER,
                                          _unread_count     INTEGER,
                                          _image_local_url  VARCHAR,
                                          _audio_local_url  VARCHAR,
                                          _video_local_url  VARCHAR
                                          ););
        [_db executeUpdate:sql];
    }
}
 
static NSString *get_duifang_id(NSString *id_1, NSString *id_2){
    NSString *user_id = UserEntity.sharedUser.user_id;
    
    if ([id_1 isEqualToString:user_id]) {
        return id_2;
    }
    return id_1;
}
@end
