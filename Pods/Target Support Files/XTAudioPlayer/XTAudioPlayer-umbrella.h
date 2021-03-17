#ifdef __OBJC__
#import <UIKit/UIKit.h>
#else
#ifndef FOUNDATION_EXPORT
#if defined(__cplusplus)
#define FOUNDATION_EXPORT extern "C"
#else
#define FOUNDATION_EXPORT extern
#endif
#endif
#endif

#import "XTAudioPlayer.h"
#import "XTDataManager.h"
#import "XTDownloader.h"
#import "XTPlayerConfiguration.h"
#import "XTRangeManager.h"
#import "XTRangeModel.h"

FOUNDATION_EXPORT double XTAudioPlayerVersionNumber;
FOUNDATION_EXPORT const unsigned char XTAudioPlayerVersionString[];

