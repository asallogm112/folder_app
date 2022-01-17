//
//  Mp4Codec.hpp
//  Folder
//
//  Created by chen on 2021/9/25.
//  Copyright © 2021 CJ. All rights reserved.
//

#ifndef Mp4Codec_hpp
#define Mp4Codec_hpp

#include <stdio.h>
#include <sys/types.h>
#include <vector>
#include "Mp4Boxes.hpp"

class Mp4BoxFtyp;
class Mp4BoxMoov;
class Mp4BoxMdat;

//class byte buffer
class ByteBuffer {

private:
    FILE *fd;
    uint64_t position; //for write
    
public:
    uint64_t length; //for read
    
public:
    std::vector<uint8_t> vdata;
    
public:
    ByteBuffer();
    ~ByteBuffer();
    
    uint64_t cur_pos();
    uint64_t skip(size_t size);
    
    int read_path(const char *path);
    int write_path(const char *path);
    void finish();
    
public:
    uint16_t read_2bytes();
    uint32_t read_4bytes();
    uint64_t read_8bytes();
    uint8_t *read_bytes(uint32_t size);
    
public:
    void write_2bytes(uint16_t value);
    void write_4bytes(uint32_t value);
    void write_8bytes(uint64_t value);
    void write_bytes(uint8_t *bytes, size_t length);
    void write_zero(size_t len);
    void update_size(uint64_t pos, uint32_t size);
};
// --- --- byte buffer end --- ---
 
class Mp4BoxTrak;

//class muxer
class Mp4Muxer {
    
private:
    void addSample(Mp4BoxTrak *trak, uint8_t *data, uint32_t length);
    
public:
    Mp4BoxFtyp *ftyp;
    Mp4BoxMoov *moov;
    Mp4BoxMdat *mdat;
    ByteBuffer *buffer; //for box
    
public:
    Mp4Muxer();
    ~Mp4Muxer();
    
    int demuxPath(const char *path);
    int createPath(const char *path);
    
    void addAvcC(uint8_t *data,size_t length);
    //stsd stts stsc stco(co64) stsz stss ctts
    void addAudioFrame(uint8_t *data, uint32_t length);
    void addVideoFrame(uint8_t *data, uint32_t length);
    void addVideoKeyFrame(uint8_t *data, uint32_t length, size_t frame_index);
    
    void finish();
};

#endif /* Mp4Codec_hpp */
