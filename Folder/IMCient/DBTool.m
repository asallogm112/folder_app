//
//  DBTool.m
//  NettyTest
//
//  Created by chen on 2020/2/4.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "DBTool.h"
#import "AbstractPacket.h"
#import "UserEntity.h"

#import <FMDB.h>
#import <MJExtension.h>
#import <objc/message.h>

const NSUInteger kChatPageSize = 16;

@interface DBTool ()
@property (nonatomic, strong)  FMDatabase *db;
@end
 
@implementation DBTool

+(instancetype)sharedInstance{
    static dispatch_once_t onceToken;
    static DBTool *instance;
    dispatch_once(&onceToken, ^{
        instance = [[DBTool alloc]init];
        [instance commonInit];
    });
    return instance;
}

-(void)commonInit{
    NSString *path = [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject] stringByAppendingPathComponent:@"offline_db.sqlite"];
    self.db = [FMDatabase databaseWithPath:path];
//    NSLog(@"---++ offline_db: %@ ---- : ",path);
    if ([self.db open]) {
        [self createTableIfNotExists:[ChatPacket class]];
        [self createTableIfNotExists:[ChatSession class]];
    }
}

#pragma mark - Class methods
+(void)insertMsg:(ChatPacket *)msg{
    [[self sharedInstance] insertMsg:msg];
}
   
+(void)insertOrUpdateSession:(ChatSession *)session{
    [[self sharedInstance] insertOrUpdateSession:session];
}
 
+(NSMutableArray *)allSessions{
    return [[self sharedInstance] allSessions];
}
 
+(NSArray *)msgArrayFrom_id:(int)cursor_id dui_fang_id:(NSString *)dui_fang_id{
    return [[self sharedInstance] msgArrayFrom_id:cursor_id dui_fang_id:dui_fang_id];
}

+(void)updateMsgStatus:(AbstractPacket *)receipt{
    [[self sharedInstance] updateMsgStatus:receipt];
}

+(ChatSession *)latest_session:(NSString *)sender_id{
    return [[self sharedInstance] latest_session:sender_id];
}

+(int)all_session_unread_count{
    return [[self sharedInstance] all_session_unread_count];
}

+(void)mark_all_as_read{
    [[self sharedInstance] mark_all_as_read];
}

+(void)clearSessionById:dui_fang_id{
    [[self sharedInstance] clearSessionById:dui_fang_id];
}

+(void)clearAllHistory{
    NSString *sql_msgs = @"delete from ChatPacket";
    NSString *sql_sessions = @"delete from ChatSession";
    
    DBTool *tool = [self sharedInstance];
    [tool.db executeStatements:sql_msgs];
    [tool.db executeStatements:sql_sessions];
}

+(void)stick_to_top:(int)msg_id{
    [[self sharedInstance] stick_to_top:msg_id];
}

-(void)stick_to_top:(int)msg_id{
    NSString *sql = [NSString stringWithFormat:@"select * from ChatSession where _sticky_on_top >= 1 and _msg_id = %d ", msg_id];
    
    FMResultSet *result_set = [self.db executeQuery:sql];
    
    if (result_set.next) {
        
        NSString *update = [NSString stringWithFormat:@"update ChatSession set _sticky_on_top = 0 where _msg_id = %d", msg_id];
        [self.db executeUpdate:update];
    }else{
        NSString *update = [NSString stringWithFormat:@"update ChatSession set _sticky_on_top = 1 where _msg_id = %d", msg_id];
        [self.db executeUpdate:update];
    }
}

+(void)deleteSessionById:(int)msg_id{
    [[self sharedInstance] deleteSessionById:msg_id];
}

-(void)deleteSessionById:(int)msg_id{
    NSString *sql = [NSString stringWithFormat:@"delete from ChatSession where _id = %d or _msg_id = %d", msg_id, msg_id];
    
    [self.db executeUpdate:sql];
}

+(void)deleteAllSessions{
    [[self sharedInstance] deleteAllSessions];
}

-(void)deleteAllSessions{
    
}

#pragma mark - 实例方法
#pragma mark - 更新该聊天对象,所有消息为已读 -> sender_id = 对方id

-(int)all_session_unread_count{ //根据 _receiver_id = me , 排除自己发的 && msg_status < MsgStatus_Read
    
    NSString *sql = [NSString stringWithFormat:@"select count(_id) from ChatPacket where _msg_status == %zd and _receiver_id = %@", MsgStatus_Received, UserEntity.sharedUser.user_id];
     
    FMResultSet *result_set = [self.db executeQuery:sql];
    if (result_set.next) {
        return [result_set intForColumnIndex:0];
    }
    return 0;
}

-(void)mark_all_as_read{ //exclude audio, 点击才为已读 (and _id > 0, removed at 22-04-15)
    
    NSString *sql = [NSString stringWithFormat:@"update ChatPacket set _msg_status = %zd where _msg_type != %zd ", MsgStatus_Read, MsgType_Audio];
    [self.db executeUpdate:sql];
}

-(void)insertMsg:(ChatPacket *)msg {
    [self doInsert:msg];
}
 
-(void)insertOrUpdateSession:(ChatSession *)session{
    
    NSString *dui_fang_id;
    if ([session.sender_id isEqualToString:UserEntity.sharedUser.user_id]) {
        dui_fang_id = session.receiver_id;
    }else{
        dui_fang_id = session.sender_id;
    }
    
    NSString *sql = [NSString stringWithFormat:@"select _id from ChatSession where _sender_id = %@ or _receiver_id = %@ ",dui_fang_id, dui_fang_id];
 
    FMResultSet *resultSet = [self.db executeQuery:sql];
    
    if (resultSet.next) {
        [self updateSession:session];
    }else{
        [self doInsert:session];
    }
    [resultSet close];
}

-(void)updateSession:(ChatSession *)session{
    
    NSMutableString *sql_string = [NSMutableString stringWithFormat:@"update ChatSession set _msg_id = %d ",session.msg_id];
    NSMutableDictionary *keyValues = session.mj_keyValues;
    
    NSString *dui_fang_id;
    if ([session.sender_id isEqualToString:UserEntity.sharedUser.user_id]) {
        dui_fang_id = session.receiver_id;
    }else{
        dui_fang_id = session.sender_id;
    }
    
    [keyValues removeObjectForKey:@"sticky_on_top"];
    
    for (NSString *key in keyValues.allKeys) {
        [sql_string appendFormat:@", _%@ = ? ",key];
    }
    [sql_string appendFormat:@" where _sender_id = %@ or _receiver_id = %@",dui_fang_id, dui_fang_id];
    
    [self.db executeUpdate:sql_string withArgumentsInArray:keyValues.allValues];
}

-(ChatSession *)latest_session:(NSString *)sender_id { //session 最后一个对话内容, 用于是否 加 time cell
    
    NSString *querySql = [NSString stringWithFormat:@"select * from ChatSession where _sender_id = %@ or _receiver_id = %@ order by _create_timestamp desc", sender_id, sender_id];
     
    FMResultSet *set = [self.db executeQuery:querySql];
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

-(NSMutableArray *)allSessions{
    
    NSString *querySql = @"select * from ChatSession order by _sticky_on_top desc , _sort_weight desc , _create_timestamp desc";
    
    FMResultSet *set = [self.db executeQuery:querySql];
    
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
        
        NSString *dui_fang_id;
        if ([UserEntity.sharedUser.user_id isEqualToString:session.sender_id]) { //自己发送的 -> key = receiver_id
            dui_fang_id = session.receiver_id;
        }else{
            dui_fang_id = session.sender_id;
        }
        session.unread_count = [self session_unread_count:dui_fang_id];
    }
    return all_sessions;
}

-(int)session_unread_count:(NSString *)dui_fang_id{ //sender_id = 对方_id
    
    NSString *sql = [NSString stringWithFormat:@"select count(_id) from ChatPacket where _msg_status == %zd and _sender_id = %@", MsgStatus_Received , dui_fang_id];
    
    FMResultSet *result_set = [self.db executeQuery:sql];
    if (result_set.next) {
        int session_unread_count = [result_set intForColumnIndex:0];
        return session_unread_count;
    }
    return 0;
}
  
-(NSArray *)msgArrayFrom_id:(int)cursor_id dui_fang_id:(NSString *)dui_fang_id{ //一定要传递 对方的 id
    
    //where (_sender_id = %@ or _receiver_id = %@) and _id < 最上方 id ,因为存在新增数据
    NSString *querySql = [NSString stringWithFormat:@"select * from ChatPacket where (_receiver_id = %@ or _sender_id = %@ ) and _id < %@ order by _id desc limit 0 , %@", dui_fang_id, dui_fang_id, @(cursor_id), @(kChatPageSize)]; //limit 0 , 16 ; _id < cursor_id 因为存在新增数据
     
    FMResultSet *set = [self.db executeQuery:querySql];
    
    NSMutableArray *tempArray = [NSMutableArray new];
    
    while (set.next) {
        NSMutableDictionary *tempDic=[NSMutableDictionary new];
        for (int i = 0; i < [set columnCount]; i++) {
            
            NSString *key = [[set columnNameForIndex:i] stringByReplacingCharactersInRange:NSMakeRange(0, 1) withString:@""];
            [tempDic setValue:[set objectForColumnIndex:i] forKey:key]; //反射成实体类 , 要把 所有 '_' 前缀 替换陈 ''
        }
        [tempArray addObject:tempDic];
    }
    [set close];
     
    NSMutableArray *msg_array = [ChatPacket mj_objectArrayWithKeyValuesArray:tempArray];
    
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
 
-(void)updateMsgStatus:(AbstractPacket *)receipt{
    
    NSString *msgSql = [NSString stringWithFormat:@"update ChatPacket set _msg_status = %d where _msg_id = %d",receipt.msg_status,receipt.msg_id];
     
    NSString *sessionSql = [NSString stringWithFormat:@"update ChatSession set _msg_status = %d where _msg_id = %d ",receipt.msg_status,receipt.msg_id];
      
    [self.db executeUpdate:msgSql];
    [self.db executeUpdate:sessionSql];
}

-(void)clearSessionById:dui_fang_id{
    
    NSString *chat_sql = [NSString stringWithFormat:@"delete from ChatPacket where _sender_id = %@ or _receiver_id = %@ ",dui_fang_id, dui_fang_id];
    [self.db executeUpdate:chat_sql];
    
    NSString *session_sql = [NSString stringWithFormat:@"update ChatSession set _text = '' , _msg_type = %zd where _sender_id = %@ or _receiver_id = %@ ", MsgType_Text, dui_fang_id, dui_fang_id];
    [self.db executeUpdate:session_sql];
}

#pragma mark ===== table =====
-(void)createTableIfNotExists:(Class)class{
    
    NSString *tableName = NSStringFromClass(class);
    
    if([self.db tableExists:tableName] == NO){
        NSMutableString *createTableSql = [NSMutableString stringWithFormat:@"create table if not exists %@ (_id integer primary key autoincrement",tableName];
        
        Class childClass = class;
        Class superClass = class_getSuperclass(childClass);
        if (!(superClass == [NSObject class] || superClass == [NSManagedObject class])) { //是子类
             [self createSql:superClass sql:createTableSql]; //是子类
        }
        [self createSql:childClass sql:createTableSql];
        [createTableSql appendString:@" ) "];
        [self.db executeUpdate:createTableSql];
    }
}

-(void)createSql:(Class)class sql:(NSMutableString *)createTableSql{
    
    unsigned int outCount;
    Ivar *ivars = class_copyIvarList(class, &outCount);
    
    for(int i = 0; i < outCount; i++) {
        
        Ivar ivar = ivars[i];
        NSString *key = [NSString stringWithUTF8String:ivar_getName(ivar)]; //_property
        
        if ([key isEqualToString:@"_token"]) { //不创建字段, 没用
            continue;
        }else if ([key isEqualToString:@"_id"]) { //不创建字段,之前已经创建过了
            continue;
        }else{
            NSString *type = [NSString stringWithUTF8String:ivar_getTypeEncoding(ivar)];//数据类型
            type = [self getSqlType:type];
            if ([@"_msg_id" isEqualToString:key]) {
                [createTableSql appendFormat:@" , %@ %@ UNIQUE",key,type];
            }else{
                [createTableSql appendFormat:@" , %@ %@ ",key,type];
            }
        }
    }
    free(ivars);
}
 
-(NSString *)getSqlType:(NSString *)type{
    if([type isEqualToString:@"i"]||[type isEqualToString:@"I"]||
             [type isEqualToString:@"s"]||[type isEqualToString:@"S"]||
             [type isEqualToString:@"q"]||[type isEqualToString:@"Q"]||
             [type isEqualToString:@"b"]||[type isEqualToString:@"B"]||
             [type isEqualToString:@"c"]||[type isEqualToString:@"C"]|
             [type isEqualToString:@"l"]||[type isEqualToString:@"L"]) {
        return @"integer";
    }else if([type isEqualToString:@"f"]||[type isEqualToString:@"F"]||
             [type isEqualToString:@"d"]||[type isEqualToString:@"D"]){
        return @"real";
    }else{
        return @"text";
    }
}

-(void)doInsert:(NSObject *)msgClass{
    
    NSMutableString *insertSql = [NSMutableString stringWithFormat:@"replace into %@ (",NSStringFromClass(msgClass.class)];
    
    NSMutableDictionary *keyValues = msgClass.mj_keyValues;
    [keyValues removeObjectForKey:@"token"];
    [keyValues removeObjectForKey:@"id"];
    
    NSArray *keys = keyValues.allKeys;
    
    for (int i = 0; i < keys.count; i++) {
        NSString *key = keys[i];
        [insertSql appendFormat:@" _%@ ",key];
        if (i == keys.count-1) { //拼接完成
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
    [self.db executeUpdate:insertSql withArgumentsInArray:keyValues.allValues];
}
 
@end
