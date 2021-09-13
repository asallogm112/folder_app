//
//  VideoCache.m
//  Folder
//
//  Created by chen on 2020/7/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "VideoCache.h"
#import "Utils.h"
#import "CacheRangeModel.h"

@interface VideoCache ()

@property (nonatomic, strong) NSFileHandle *readHandle;
@property (nonatomic, strong) NSFileHandle *writeHandle;
@property (nonatomic, strong) NSString *cacheDirectory;
@property (nonatomic, strong) NSString *fileURL;
@property (nonatomic, strong) NSMutableArray *cachedRange;

@property (nonatomic, strong) NSString *contentType; //used for add new attr
@property (nonatomic, assign) long long contentLength; //used for add new attr

@end

@implementation VideoCache

-(instancetype)initWithURL:(NSString *)fileURL{
    self = [super init];
    if (self) {
        self.cachedRange = [NSMutableArray new];
        
        self.fileURL = fileURL;
        self.cacheDirectory = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject stringByAppendingPathComponent:@"VideoCache"];
        
        if ([[NSFileManager defaultManager] fileExistsAtPath:self.cacheDirectory] == NO) {
            [[NSFileManager defaultManager] createDirectoryAtPath:self.cacheDirectory withIntermediateDirectories:YES attributes:nil error:nil];
        }
        
        NSString *fileName = [Utils md5:[fileURL stringByDeletingPathExtension]];
        NSString *filePath = [self.cacheDirectory stringByAppendingPathComponent:fileName];
        
        if ([[NSFileManager defaultManager] fileExistsAtPath:filePath] == NO) {
            [[NSFileManager defaultManager] createFileAtPath:filePath contents:nil attributes:nil];
        }
        self.readHandle = [NSFileHandle fileHandleForReadingAtPath:filePath];
        self.writeHandle = [NSFileHandle fileHandleForWritingAtPath:filePath];
         
        NSArray *cachedRange = [self fileAttributes][@"CachedRange"];
        [self.cachedRange addObjectsFromArray:cachedRange];
        for (NSValue *value in cachedRange) {
            [self combineRange:[value rangeValue]];
        }
    }
    return self;
}

-(void)combineRange:(NSRange)range{
     
    BOOL isCombined = NO;
    for (int i = 0; i < self.cachedRange.count; i++) {
        NSRange current = [self.cachedRange[i] rangeValue];
        
        if (current.location + current.length == range.location) {
            isCombined = YES;
            NSRange combine = NSUnionRange(current, range);
            [self.cachedRange replaceObjectAtIndex:i withObject:[NSValue valueWithRange:combine]];
            break;
        }else if(range.location + range.length == current.location){
            isCombined = YES;
            NSRange combine = NSUnionRange(current, range);
            [self.cachedRange replaceObjectAtIndex:i withObject:[NSValue valueWithRange:combine]];
            break;
        }else if (NSIntersectionRange(current, range).length){
            isCombined = YES;
            NSRange combine = NSUnionRange(current, range);
            [self.cachedRange replaceObjectAtIndex:i withObject:[NSValue valueWithRange:combine]];
            break;
        }
    }
    if (isCombined == NO) {
        [_cachedRange addObject:[NSValue valueWithRange:range]];
    }
}

-(void)addData:(NSData *)data location:(long long)location{
    
    @synchronized (self.writeHandle) {
        NSRange range = NSMakeRange(location, data.length);
        
        [self combineRange:range];
        
        [self.writeHandle seekToFileOffset:location];
        [self.writeHandle writeData:data];
        
        if (self.contentType == nil) {
            self.contentType = @"";
        }
        NSDictionary *attributes = @{@"Content-Type":self.contentType,
                                      @"Content-Length":@(self.contentLength),
                                      @"CachedRange":self.cachedRange
                                    };
        [self addAttributes:attributes];
    }
}

-(NSData *)dataFromOffset:(long long)offset length:(long long)length{
    @synchronized (self.readHandle) {
        [self.readHandle seekToFileOffset:offset];
        NSData *data = [self.readHandle readDataOfLength:length];
        return data;
    }
}

-(NSDictionary *)fileAttributes{
    NSString *fileName = [Utils md5:[self.fileURL stringByDeletingPathExtension]];
    NSString *filePath = [self.cacheDirectory stringByAppendingPathComponent:fileName];
    filePath = [filePath stringByAppendingString:@"_info"];
    NSDictionary *attributes = [NSKeyedUnarchiver unarchiveObjectWithFile:filePath];
    self.contentType = attributes[@"Content-Type"];
    self.contentLength = [attributes[@"Content-Length"] longLongValue];
    return attributes;
}

-(void)addAttributes:(NSDictionary *)attributes{
    NSString *fileName = [Utils md5:[self.fileURL stringByDeletingPathExtension]];
    NSString *filePath = [self.cacheDirectory stringByAppendingPathComponent:fileName];
    filePath = [filePath stringByAppendingString:@"_info"];
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:attributes];
    [data writeToFile:filePath atomically:YES];
    self.contentType = attributes[@"Content-Type"];
    self.contentLength = [attributes[@"Content-Length"] longLongValue];
}
    
-(NSUInteger)totalSize{
    NSUInteger size = 0;
    NSDirectoryEnumerator *enumerator = [[NSFileManager defaultManager] enumeratorAtPath:self.cacheDirectory];
    for (NSString *fileName in enumerator) {
        NSString *path = [self.cacheDirectory stringByAppendingPathComponent:fileName];
        NSDictionary *attrs = [[NSFileManager defaultManager] attributesOfItemAtPath:path error:nil];
        size += [attrs fileSize];
    }
    return size;
}

-(NSMutableArray *)filterCachedRange:(NSRange)requestedRange{
    
    @synchronized (self.cachedRange) {
        NSMutableArray *requestedRangeArray = [NSMutableArray new];
        for (NSValue *value in self.cachedRange) {
            NSRange cached = [value rangeValue];
            NSRange intersect = NSIntersectionRange(requestedRange, cached);
            if (intersect.length) {
                CacheRangeModel *model = [CacheRangeModel new];
                model.isLocal = YES;
                model.range = intersect;
                NSUInteger location = intersect.location + intersect.length;
                requestedRange = NSMakeRange(location, requestedRange.location + requestedRange.length - location);
                [requestedRangeArray addObject:model];
            }
        }
        if (requestedRangeArray.count == 0 || (requestedRange.location && requestedRange.length)) {
            CacheRangeModel *model = [CacheRangeModel new];
            model.isLocal = NO;
            model.range = requestedRange;
            [requestedRangeArray addObject:model];
        }
        return requestedRangeArray;
    }
}

- (void)removeAllVideo {
    [[NSFileManager defaultManager] removeItemAtPath:self.cacheDirectory error:nil];
    [[NSFileManager defaultManager] createDirectoryAtPath:self.cacheDirectory
            withIntermediateDirectories:YES
                             attributes:nil
                                  error:NULL];
}

-(NSData *)removeExpiredVideo{
    NSData *data = [self.readHandle availableData];
    return data;
}

-(void)clearAllCache{
    [[NSFileManager defaultManager] removeItemAtPath:self.cacheDirectory error:nil];
}

-(void)dealloc{
    [self.readHandle closeFile];
    [self.writeHandle closeFile];
}

@end
