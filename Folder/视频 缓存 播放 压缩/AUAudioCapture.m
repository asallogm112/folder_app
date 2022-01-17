//
//  AUAudioCapture.m
//  Folder
//
//  Created by chen on 2021/10/10.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "AUAudioCapture.h"
#import <AVFoundation/AVFoundation.h>
#import <VideoToolbox/VideoToolbox.h>


@implementation AUAudioCapture

-(void)initCapture{
    
    AudioComponentDescription acds;
    acds.componentType = kAudioUnitType_Output;
    acds.componentSubType = kAudioUnitSubType_RemoteIO;
    acds.componentManufacturer = kAudioUnitManufacturer_Apple;
    acds.componentFlags = 0;
    acds.componentFlagsMask = 0;
    
    AudioUnit au_instance;
    AudioComponent audioComponent = AudioComponentFindNext(NULL, &acds);
    AudioComponentInstanceNew(audioComponent, &au_instance);
    
    AURenderCallbackStruct callback;
    callback.inputProcRefCon = (__bridge void *)self;
    callback.inputProc = NULL; //AudioInputCallback
    
    AudioUnitSetProperty(au_instance, kAudioOutputUnitProperty_SetInputCallback, kAudioUnitScope_Global, 1, &callback, sizeof(callback));
    
}

@end
