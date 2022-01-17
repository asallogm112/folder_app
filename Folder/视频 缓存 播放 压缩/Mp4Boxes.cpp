//
//  Mp4Boxes.cpp
//  Folder
//
//  Created by chen on 2021/9/26.
//  Copyright © 2021 CJ. All rights reserved.
//

#include "Mp4Boxes.hpp"
#include "Mp4Muxer.hpp"

//class base box
MP4BoxBase::MP4BoxBase(){
    small_size = 0;
    large_size = 0;
    start_pos = 0;
    nb_header = 0;
}

MP4BoxBase::~MP4BoxBase(){
    for (MP4BoxBase *box : boxes) {
        delete box;
        box = NULL;
    }
    boxes.clear();
}

MP4BoxBase* MP4BoxBase::probe_box(ByteBuffer *buffer){
    
    uint64_t start_pos = buffer->cur_pos();
    
    uint32_t small_size = buffer->read_4bytes();
    uint64_t large_size = small_size;
    
    Mp4BoxType type = (Mp4BoxType)buffer->read_4bytes();
    
    if (small_size == 1) {
        large_size = buffer->read_8bytes();
    }
    if (type == Mp4BoxTypeUUID) {
        buffer->skip(16);
    }
    
    MP4BoxBase *box = NULL;
    
    switch (type) {
        case Mp4BoxTypeFTYP: box = new Mp4BoxFtyp(); break;
        case Mp4BoxTypeMOOV: box = new Mp4BoxMoov(); break;
        case Mp4BoxTypeMVHD: box = new Mp4BoxMvhd(); break;
        case Mp4BoxTypeTRAK: box = new Mp4BoxTrak(); break;
        case Mp4BoxTypeTKHD: box = new Mp4BoxTkhd(); break;
        case Mp4BoxTypeMDIA: box = new Mp4BoxMdia(); break;
        case Mp4BoxTypeMDHD: box = new Mp4BoxMdhd(); break;
        case Mp4BoxTypeMINF: box = new Mp4BoxMinf(); break;
        
        case Mp4BoxTypeSTBL: box = new Mp4BoxStbl(); break;
        case Mp4BoxTypeSTSD: box = new Mp4BoxStsd(); break;
        case Mp4BoxTypeAVC1: box = new Mp4BoxAvc1(); break;
        case Mp4BoxTypeAVCC: box = new Mp4BoxAvcC(); break;
        case Mp4BoxTypeMP4A: box = new Mp4BoxMp4a(); break;
        case Mp4BoxTypeESDS: box = new Mp4BoxEsds(); break;
            
        case Mp4BoxTypeSTTS: box = new Mp4BoxStts(); break;
        case Mp4BoxTypeSTSC: box = new Mp4BoxStsc(); break;
        case Mp4BoxTypeSTCO: box = new Mp4BoxStco(); break;
        case Mp4BoxTypeSTSZ: box = new Mp4BoxStsz(); break;
        case Mp4BoxTypeSTSS: box = new Mp4BoxStss(); break;
        case Mp4BoxTypeMDAT: box = new Mp4BoxMdat(); break;
        case Mp4BoxTypeUUID: box = new Mp4BoxUUID(); break;
        case Mp4BoxTypeForbidden: box = NULL;
        default: box = new Mp4BoxFree(); break;
    }
    
    box->small_size = small_size;
    box->large_size = large_size;
    box->box_type = type;
    box->start_pos = start_pos;
    
    return box;
}

size_t MP4BoxBase::box_size(){
    
    if (small_size == 1) {
        return large_size;
    }
    return small_size;
}

int MP4BoxBase::decode(ByteBuffer *buffer){
    
    decode_header(buffer); //header
    
    uint16_t length = buffer->cur_pos() - start_pos;
    nb_header = length;
    
    decode_boxes(buffer); //boxes
    return 0;
}

int MP4BoxBase::decode_header(ByteBuffer *buffer){ //noop
    
    return 0;
}

int MP4BoxBase::decode_boxes(ByteBuffer *buffer){ //noop
    
    return 0;
}

int MP4BoxBase::encode(ByteBuffer *buffer){
    
    this->start_pos = buffer->cur_pos();
    
    encode_header(buffer); //encode_header
    
    encode_boxes(buffer); //encode_boxes
    
    nb_header =  (uint32_t)(buffer->cur_pos() - start_pos);
    buffer->update_size(start_pos, nb_header);
    
    return 0;
}

int MP4BoxBase::encode_header(ByteBuffer *buffer){
    
    buffer->write_4bytes(small_size);
    buffer->write_4bytes(box_type);
    
    if (small_size == 1) {
        buffer->write_8bytes(large_size);
    }
    
    if (box_type == Mp4BoxTypeUUID) {
        buffer->write_zero(16);
    }
    return 0;
}

int MP4BoxBase::encode_boxes(ByteBuffer *buffer){
    
    return 0;
};
//---- end base ----


//class full box
Mp4BoxFull::Mp4BoxFull(){
    version = 0;
    flag = 0;
}

Mp4BoxFull::~Mp4BoxFull(){
    
}

int Mp4BoxFull::decode_header(ByteBuffer *buffer){
    
    uint32_t b = buffer->read_4bytes();
    version = b >> 24;
    flag = (b & 0xffffff);
    
    return 0;
}

int Mp4BoxFull::encode_header(ByteBuffer *buffer){
    
    MP4BoxBase::encode_header(buffer);
    
    uint32_t b = (version << 24) | flag;
    
    buffer->write_4bytes(b);
    return 0;
}

//class ftyp
Mp4BoxFtyp::Mp4BoxFtyp(){
    box_type = Mp4BoxTypeFTYP;
    minor_version = 112110;
    major_brand = Mp4BoxBrandISOM;
    compatible_brands.push_back(Mp4BoxBrandISOM);
    compatible_brands.push_back(Mp4BoxBrandISO2);
    compatible_brands.push_back(Mp4BoxBrandMSDH);
    compatible_brands.push_back(Mp4BoxBrandMSIX);
}

Mp4BoxFtyp::~Mp4BoxFtyp(){
    compatible_brands.clear();
}

int Mp4BoxFtyp::decode_header(ByteBuffer *buffer){
    
    major_brand = (Mp4BoxBrand)buffer->read_4bytes();
    minor_version = buffer->read_4bytes();
    
    uint64_t left = box_size() - (buffer->cur_pos() - start_pos);
    
    if (left > 0) {
        compatible_brands.resize(left / 4);
        for (int i = 0; i < compatible_brands.size(); i++) {
            compatible_brands[i] = (Mp4BoxBrand)buffer->read_4bytes();
        }
    }
    return 0;
}

int Mp4BoxFtyp::encode_header(ByteBuffer *buffer){
    
    MP4BoxBase::encode_header(buffer);
    
    buffer->write_4bytes(major_brand);
    buffer->write_4bytes(minor_version);
    
    if (compatible_brands.size()) {
        for (Mp4BoxBrand brand : compatible_brands) {
            buffer->write_4bytes(brand);
        }
    }
    return 0;
}

//class moov
Mp4BoxMoov::Mp4BoxMoov(){
    box_type = Mp4BoxTypeMOOV;
    
    mvhd = new Mp4BoxMvhd;
    
//    audioTrak = new Mp4BoxTrak;
    audioTrak = NULL;
    videoTrak = new Mp4BoxTrak;
    videoTrak->tkhd->height = 644;
    videoTrak->tkhd->width = 322;
    
//    audioTrak->mdia->mdhd->timescale = 44100;
    videoTrak->mdia->mdhd->timescale = 15360;
    
//    audioTrak->tkhd->track_ID = 1;
    videoTrak->tkhd->track_ID = 2;
}

Mp4BoxMoov::~Mp4BoxMoov(){
}

int Mp4BoxMoov::decode_boxes(ByteBuffer *buffer){
    
    MP4BoxBase *box = NULL;
    
    while (box_size() > (buffer->cur_pos() - start_pos)) {
        
        box = probe_box(buffer);
        
        if (box == NULL) {
            break;
        }
        
        box->decode(buffer);
        
        if (box->box_type == Mp4BoxTypeMVHD) {
            mvhd = (Mp4BoxMvhd *)box;
        }
        else if (box->box_type == Mp4BoxTypeTRAK) {
            
            Mp4BoxTrak *track = (Mp4BoxTrak *)box;
            if (track->tkhd->height > 0) {
                videoTrak = track;
            }else{
                audioTrak = track;
            }
        }
    }
    return 0;
}

int Mp4BoxMoov::encode_boxes(ByteBuffer *buffer){
    
    mvhd->encode(buffer);
    
    if (audioTrak != NULL) {
        audioTrak->encode(buffer);
    }
    if (videoTrak != NULL) {
        videoTrak->encode(buffer);
    }
    return 0;
}

//class mvhd
Mp4BoxMvhd::Mp4BoxMvhd(){
    box_type            = Mp4BoxTypeMVHD;
    creation_time       = 112;
    modification_time   = 223;
    timescale           = 1000;
    duration            = 334;
    rate                = 0x00010000; // typically 1.0
    volume              = 0x0100; // typically, full volume
    reserved0           = 0;
    reserved1           = 0;
    next_track_ID       = 3;
    
    memset(matrix, 0, 9);
    memset(pre_defined, 0, 6);
}

Mp4BoxMvhd::~Mp4BoxMvhd(){
    
}

int Mp4BoxMvhd::decode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::decode_header(buffer);
    if (version) {
        creation_time        = buffer->read_8bytes();
        modification_time    = buffer->read_8bytes();
        timescale            = buffer->read_4bytes();
        duration      = buffer->read_8bytes();
    }else{
        creation_time        = buffer->read_4bytes();
        modification_time    = buffer->read_4bytes();
        timescale            = buffer->read_4bytes();
        duration      = buffer->read_4bytes();
    }
    
    rate = buffer->read_4bytes();
    volume = buffer->read_2bytes();
    
    buffer->skip(2);
    buffer->skip(4);
    buffer->skip(4);
    
    buffer->skip(4 * 9); //matrix
    buffer->skip(4 * 6); //reserved
    
    next_track_ID = buffer->read_4bytes();

    return 0;
}

int Mp4BoxMvhd::encode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::encode_header(buffer);
    
    if (version) {
        buffer->write_8bytes(creation_time);
        buffer->write_8bytes(modification_time);
        buffer->write_4bytes(timescale);
        buffer->write_8bytes(duration);
    }else{
        buffer->write_4bytes((uint32_t)creation_time);
        buffer->write_4bytes((uint32_t)modification_time);
        buffer->write_4bytes(timescale);
        buffer->write_4bytes((uint32_t)duration);
    }
    
    buffer->write_4bytes(rate);
    buffer->write_2bytes(volume);
    
    buffer->write_zero(2);
    buffer->write_zero(8);
    
    buffer->write_zero(36);
    
    buffer->write_zero(24);
    
    buffer->write_4bytes(next_track_ID);
    
    return 0;
}


//class trak
Mp4BoxTrak::Mp4BoxTrak(){
    box_type = Mp4BoxTypeTRAK;
    tkhd = new Mp4BoxTkhd;
    mdia = new Mp4BoxMdia;
}

Mp4BoxTrak::~Mp4BoxTrak(){
}

int Mp4BoxTrak::decode_boxes(ByteBuffer *buffer){
    
    MP4BoxBase *box = NULL;
    
    while (this->box_size() > (buffer->cur_pos() - start_pos)) {
        
        box = probe_box(buffer);
        
        if (box == NULL) {
            break;
        }
        
        box->decode(buffer);
        
        if (box->box_type == Mp4BoxTypeTKHD) {
            tkhd = (Mp4BoxTkhd *)box;
        }
        else if (box->box_type == Mp4BoxTypeMDIA) {
            mdia = (Mp4BoxMdia *)box;
        }
    }
    return 0;
}

int Mp4BoxTrak::encode_boxes(ByteBuffer *buffer){
    
    tkhd->encode(buffer);
    mdia->encode(buffer);
    
    return 0;
}

//class tkhd
Mp4BoxTkhd::Mp4BoxTkhd(){
    box_type = Mp4BoxTypeTKHD;
    creation_time = 11;
    modification_time = 22;
    track_ID = 0;
    duration = 0;
    width = 1280;
    height = 720;
}

Mp4BoxTkhd::~Mp4BoxTkhd(){
    
}

int Mp4BoxTkhd::decode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::decode_header(buffer);
    
    if (version == 1) {
        creation_time       = buffer->read_8bytes();
        modification_time   = buffer->read_8bytes();
        track_ID            = buffer->read_4bytes();
//        buffer->skip(4);
        duration            = buffer->read_8bytes();
    } else {
        creation_time       = buffer->read_4bytes();
        modification_time   = buffer->read_4bytes();
        track_ID            = buffer->read_4bytes();
//        buffer->skip(4);
        duration            = buffer->read_4bytes();
    }

    buffer->read_4bytes();
    buffer->read_4bytes();
    
    buffer->read_2bytes();
    buffer->read_2bytes();
    buffer->read_2bytes();
    buffer->read_2bytes();
    
    buffer->read_4bytes(); //4 * 9 = 36
    buffer->read_4bytes();
    buffer->read_4bytes();
    buffer->read_4bytes();
    buffer->read_4bytes();
    buffer->read_4bytes();
    buffer->read_4bytes();
    buffer->read_4bytes();
    buffer->read_4bytes();
    
    width = buffer->read_4bytes();
    height = buffer->read_4bytes();
    
    return 0;
}

int Mp4BoxTkhd::encode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::encode_header(buffer);
    
    if (version == 1) {
        buffer->write_8bytes(creation_time);
        buffer->write_8bytes(modification_time);
        buffer->write_4bytes(track_ID);
//        buffer->write_4bytes(0);
        buffer->write_8bytes(duration);
    } else {
        buffer->write_4bytes((uint32_t)creation_time);
        buffer->write_4bytes((uint32_t)modification_time);
        buffer->write_4bytes(track_ID);
//        buffer->write_4bytes(0);
        buffer->write_4bytes((uint32_t)duration);
    }
    buffer->write_8bytes(0);
    buffer->write_2bytes(0);
    buffer->write_2bytes(0);
    buffer->write_2bytes(0);
    buffer->write_2bytes(0);
    
    buffer->write_zero(36);
    
    buffer->write_4bytes(width);
    buffer->write_4bytes(height);

    return 0;
}

//class mdia
Mp4BoxMdia::Mp4BoxMdia(){
    box_type = Mp4BoxTypeMDIA;
    mdhd = new Mp4BoxMdhd;
    minf = new Mp4BoxMinf;
}

Mp4BoxMdia::~Mp4BoxMdia(){
}

int Mp4BoxMdia::decode_boxes(ByteBuffer *buffer){
    
    MP4BoxBase *box = NULL;
    
    while (this->box_size() > (buffer->cur_pos() - start_pos)) {
        
        box = probe_box(buffer);
        
        if (box == NULL) {
            break;
        }
        
        box->decode(buffer);
        
        if (box->box_type == Mp4BoxTypeMDHD) {
            mdhd = (Mp4BoxMdhd *)box;
        }
        else if (box->box_type == Mp4BoxTypeMINF) {
            minf = (Mp4BoxMinf *)box;
        }
    }
    return 0;
}

int Mp4BoxMdia::encode_boxes(ByteBuffer *buffer){
    
    mdhd->encode(buffer);
    minf->encode(buffer);
    return 0;
}

//class mdhd
Mp4BoxMdhd::Mp4BoxMdhd(){
    box_type = Mp4BoxTypeMDHD;
    creation_time = 0;
    modification_time = 0;
    timescale = 0;
    duration = 0;
    language = 21956;
    quality = 0;
}

Mp4BoxMdhd::~Mp4BoxMdhd(){
    
}

int Mp4BoxMdhd::decode_header(ByteBuffer *buffer) {
    
    Mp4BoxFull::decode_header(buffer);
    
    if (version == 1) {
        creation_time = buffer->read_8bytes();
        modification_time = buffer->read_8bytes();
        timescale = buffer->read_4bytes();
        duration = buffer->read_8bytes();
    }else{
        creation_time = buffer->read_4bytes();
        modification_time = buffer->read_4bytes();
        timescale = buffer->read_4bytes();
        duration = buffer->read_4bytes();
    }
    
    language = buffer->read_2bytes();
    quality = buffer->read_2bytes();
    
    return 0;
}

int Mp4BoxMdhd::encode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::encode_header(buffer);
    
    if (version == 1) {
        buffer->write_8bytes(creation_time);
        buffer->write_8bytes(modification_time);
        buffer->write_4bytes(timescale);
        buffer->write_8bytes(duration);
    }else{
        buffer->write_4bytes((uint32_t)creation_time);
        buffer->write_4bytes((uint32_t)modification_time);
        buffer->write_4bytes(timescale);
        buffer->write_4bytes((uint32_t)duration);
    }
    
    buffer->write_2bytes(language);
    buffer->write_2bytes(quality);
    return 0;
}
//=========

//class minf
Mp4BoxMinf::Mp4BoxMinf(){
    box_type = Mp4BoxTypeMINF;
    stbl = new Mp4BoxStbl;
}

Mp4BoxMinf::~Mp4BoxMinf(){
}

int Mp4BoxMinf::decode_boxes(ByteBuffer *buffer){
    
    MP4BoxBase *box = NULL;
    
    while (this->box_size() > (buffer->cur_pos() - start_pos)) {
        
        box = probe_box(buffer);
        
        if (box == NULL) {
            break;
        }
        
        box->decode(buffer);
        
        if (box->box_type == Mp4BoxTypeSTBL) {
            stbl = (Mp4BoxStbl *)box;
        }
    }
    return 0;
}

int Mp4BoxMinf::encode_boxes(ByteBuffer *buffer){
    
    stbl->encode(buffer);
    return 0;
}

//=========

//class stbl
Mp4BoxStbl::Mp4BoxStbl(){
    box_type = Mp4BoxTypeSTBL;
    stsd = new Mp4BoxStsd;
    stts = new Mp4BoxStts;
    stsc = new Mp4BoxStsc;
    stco = new Mp4BoxStco;
    stsz = new Mp4BoxStsz;
    stss = new Mp4BoxStss;
}

Mp4BoxStbl::~Mp4BoxStbl(){
}

int Mp4BoxStbl::decode_boxes(ByteBuffer *buffer){
    
    MP4BoxBase *box = NULL;
    
    while (this->box_size() > (buffer->cur_pos() - start_pos)) {
        
        box = probe_box(buffer);
        
        if (box == NULL) {
            break;
        }
        
        box->decode(buffer);
        
        if (box->box_type == Mp4BoxTypeSTSD) {
            stsd = (Mp4BoxStsd *)box;
        }
        else if (box->box_type == Mp4BoxTypeSTTS) {
            stts = (Mp4BoxStts *)box;
        }
        else if (box->box_type == Mp4BoxTypeSTSC) {
            stsc = (Mp4BoxStsc *)box;
        }
        else if (box->box_type == Mp4BoxTypeSTSZ) {
            stsz = (Mp4BoxStsz *)box;
        }
        else if (box->box_type == Mp4BoxTypeSTCO) {
            stco = (Mp4BoxStco *)box;
        }
        else if (box->box_type == Mp4BoxTypeSTSS) {
            stss = (Mp4BoxStss *)box;
        }
    }
    return 0;
}

int Mp4BoxStbl::encode_boxes(ByteBuffer *buffer){
    
    stsd->encode(buffer);
    stts->encode(buffer);
    stsc->encode(buffer);
    stco->encode(buffer);
    stss->encode(buffer);
    stsz->encode(buffer);

    return 0;
}
//=========

//class stsd
Mp4BoxStsd::Mp4BoxStsd(){
    box_type = Mp4BoxTypeSTSD;
    entry_count = 1;
    avc1 = new Mp4BoxAvc1;
}

Mp4BoxStsd::~Mp4BoxStsd(){
}

int Mp4BoxStsd::decode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::decode_header(buffer);
    
    entry_count = buffer->read_4bytes();
    
    return 0;
}

int Mp4BoxStsd::decode_boxes(ByteBuffer *buffer){
    
    MP4BoxBase *box = NULL;
    
    while (box_size() > (buffer->cur_pos() - start_pos)) {
        
        box = probe_box(buffer);
        
        if (box == NULL) {
            break;
        }
        
        box->decode(buffer);
        
        if (box->box_type == Mp4BoxTypeAVC1) {
            avc1 = (Mp4BoxAvc1 *)box;
        }
        else if (box->box_type == Mp4BoxTypeMP4A) {
            mp4a = (Mp4BoxMp4a *)box;
        }
    }
    return 0;
}


int Mp4BoxStsd::encode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::encode_header(buffer);
    
    buffer->write_4bytes(entry_count);
    
    return 0;
}

int Mp4BoxStsd::encode_boxes(ByteBuffer *buffer){
    
    avc1->encode(buffer);
    return 0;
}
//==========

//class avc1
Mp4BoxAvc1::Mp4BoxAvc1(){
    
    box_type = Mp4BoxTypeAVC1;
    avcC = new Mp4BoxAvcC;
    
    pre_defined0    = 0;
    reserved0       = 0;
    reserved1       = 0;
    frame_count     = 1;
    horizresolution = 0x00480000; // 72 dpi
    vertresolution  = 0x00480000; // 72 dpi
    depth           = 24;
    pre_defined2    = -1;
    width           = 1280;
    height          = 720;
    memset(pre_defined1, 0, 12);
    memset(compressorname, 0, 32);
}

Mp4BoxAvc1::~Mp4BoxAvc1(){
}

int Mp4BoxAvc1::decode_header(ByteBuffer *buf){
    
    buf->skip(8); //reserved: 6, data_reference_index: 2
    
    buf->skip(2);
    buf->skip(2);
    buf->skip(12);
    
    width = buf->read_2bytes();
    height = buf->read_2bytes();
    horizresolution = buf->read_4bytes();
    vertresolution = buf->read_4bytes();
    buf->skip(4);
    frame_count = buf->read_2bytes(); //42
    
    buf->skip(32);
    depth = buf->read_2bytes();
    buf->skip(2); //78
    
    return 0;
}

int Mp4BoxAvc1::decode_boxes(ByteBuffer *buffer){
    
    MP4BoxBase *box = NULL;
    
    while (box_size() > (buffer->cur_pos() - start_pos)) {
        
        box = probe_box(buffer);
        
        if (box == NULL) {
            break;
        }
        
        box->decode(buffer);
        
        if (box->box_type == Mp4BoxTypeAVCC) {
            avcC = (Mp4BoxAvcC *)box;
        }
    }
    return 0;
}

int Mp4BoxAvc1::encode_header(ByteBuffer *buffer){
    
    MP4BoxBase::encode_header(buffer);
    
    buffer->write_zero(6); //reserved: 6, data_reference_index: 2
    buffer->write_2bytes(1);
    
    buffer->write_zero(2);
    buffer->write_zero(2);
    buffer->write_zero(12); //24
    
    buffer->write_2bytes(width);
    buffer->write_2bytes(height);
    
    buffer->write_4bytes(horizresolution);
    buffer->write_4bytes(vertresolution); //36
    
    buffer->write_zero(4);
    buffer->write_2bytes(frame_count); //42
    
    buffer->write_zero(32);
    buffer->write_2bytes(depth);
    buffer->write_zero(2); //78
    
    return 0;
}

int Mp4BoxAvc1::encode_boxes(ByteBuffer *buffer){
    
    avcC->encode(buffer);
    return 0;
}
//==========

//class avcC
Mp4BoxAvcC::Mp4BoxAvcC(){
    box_type = Mp4BoxTypeAVCC;
    nb_data = 0;
}

Mp4BoxAvcC::~Mp4BoxAvcC(){
}

int Mp4BoxAvcC::decode_header(ByteBuffer *buffer){
    
    size_t left = box_size() - (buffer->cur_pos() - start_pos);
    nb_data = left;
    
    char *p = (char *)malloc(nb_data);
    memset(p, 0, nb_data);
    memcpy(p, buffer->read_bytes(nb_data), nb_data);
    
    vdata.insert(vdata.end(), p, p + nb_data);
    free(p);
    
    return 0;
}

int Mp4BoxAvcC::encode_header(ByteBuffer *buffer){
    MP4BoxBase::encode_header(buffer);
    
    buffer->write_bytes(&vdata[0], nb_data);
    return 0;
}

//mp4a
Mp4BoxMp4a::Mp4BoxMp4a(){
    data_reference_index = 1;
    reserved = 0;
    reserved2 = 0;
    pre_defined = 0;
    channel_count = 1;
    sample_rate = 44100;
    sample_size = 16;
}

Mp4BoxMp4a::~Mp4BoxMp4a(){
    sample_size = 16;
    channel_count = 2;
    sample_rate = 44100;
}

int Mp4BoxMp4a::decode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::decode_header(buffer);
    
    data_reference_index    = buffer->read_4bytes();
    reserved                = buffer->read_4bytes();
    reserved2               = buffer->read_4bytes();
    
    channel_count           = buffer->read_2bytes();
    sample_size             = buffer->read_2bytes();
    
    pre_defined             = buffer->read_4bytes();
    sample_rate             = buffer->read_4bytes();

    return 0;
}

int Mp4BoxMp4a::decode_boxes(ByteBuffer *buffer){
    
    esds = (Mp4BoxEsds *)MP4BoxBase::probe_box(buffer);
    esds->decode(buffer);
    
    return 0;
}

int Mp4BoxMp4a::encode_header(ByteBuffer *buffer){
    
    MP4BoxBase::encode_header(buffer);
    
    buffer->write_4bytes(data_reference_index);
    buffer->write_4bytes(reserved);
    buffer->write_4bytes(reserved2);
    buffer->write_4bytes(channel_count);
    buffer->write_4bytes(sample_size);
    buffer->write_4bytes(pre_defined);
    buffer->write_4bytes(sample_rate);

    return 0;
}

//class esds
Mp4BoxEsds::Mp4BoxEsds(){
    
}

Mp4BoxEsds::~Mp4BoxEsds(){
    
}

int Mp4BoxEsds::decode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::decode_header(buffer);
    
    uint32_t left_size = (uint32_t)(box_size() - (buffer->cur_pos() - start_pos));
    
    uint8_t *data = buffer->read_bytes(left_size);
    
    asc.insert(asc.end(),data, data + left_size);
    return 0;
}

//class stts entry
Mp4BoxSttsEntry::Mp4BoxSttsEntry(){
    sample_count = 1;
    sample_delta = 0;
}

Mp4BoxSttsEntry::~Mp4BoxSttsEntry(){
    
}

//class stts
Mp4BoxStts::Mp4BoxStts(){
    box_type = Mp4BoxTypeSTTS;
    entry_count = 0;
}

Mp4BoxStts::~Mp4BoxStts(){
}

int Mp4BoxStts::decode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::decode_header(buffer);
    
    entry_count = buffer->read_4bytes();
    
    if (entry_count) {
        entries.resize(entry_count);
        
        for (int i = 0; i < entry_count; i++) {
            
            Mp4BoxSttsEntry &entry = entries.at(i);
            entry.sample_count = buffer->read_4bytes();
            entry.sample_delta = buffer->read_4bytes();
        }
    }
    return 0;
}

int Mp4BoxStts::encode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::encode_header(buffer);
    
    buffer->write_4bytes(entry_count);
    for (int i = 0;i < entry_count; i++) {
        Mp4BoxSttsEntry entry = entries[i];
        buffer->write_4bytes(entry.sample_count);
        buffer->write_4bytes(entry.sample_delta);
    }
    return 0;
}

void Mp4BoxStts::addEntry(Mp4BoxSttsEntry entry){
    
    if (entries.size() > 0) {
        
        Mp4BoxSttsEntry last_entry = entries.at(entries.size() - 1);
        
        if (last_entry.sample_delta == entry.sample_delta) {
            last_entry.sample_count ++;
            entries.at(entries.size() - 1) = last_entry;
        }else{
            entry_count ++;
            entry.sample_count = 1;
            entries.push_back(entry);
        }
    }else{
        entry_count ++;
        entries.push_back(entry);
    }
}

//class stsc entry
Mp4BoxStscEntry::Mp4BoxStscEntry(){
    first_chunk        = 1;
    samples_per_chunk  = 1;
    index              = 1;
}

Mp4BoxStscEntry::~Mp4BoxStscEntry(){
}

//class stsc
Mp4BoxStsc::Mp4BoxStsc(){
    box_type = Mp4BoxTypeSTSC;
    entry_count = 0;
}

Mp4BoxStsc::~Mp4BoxStsc(){
}

int Mp4BoxStsc::decode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::decode_header(buffer);
    
    entry_count = buffer->read_4bytes();
    
    if (entry_count) {
        entries.resize(entry_count);
        
        for (int i = 0; i < entry_count; i++) {
            
            Mp4BoxStscEntry &entry = entries.at(i);
            entry.first_chunk = buffer->read_4bytes();
            entry.samples_per_chunk = buffer->read_4bytes();
            entry.index = buffer->read_4bytes();
        }
    }
    return 0;
}

int Mp4BoxStsc::encode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::encode_header(buffer);
    
    buffer->write_4bytes(entry_count);
    
    for (int i = 0;i < entries.size(); i++) {
        Mp4BoxStscEntry entry = entries[i];
        buffer->write_4bytes(entry.first_chunk);
        buffer->write_4bytes(entry.samples_per_chunk);
        buffer->write_4bytes(entry.index);
    }
    return 0;
}

void Mp4BoxStsc::addEntry(Mp4BoxStscEntry entry){
    
    if (entries.size() <= 0) {
        entry_count = 1;
        entries.push_back(entry);
    }
}

//class stsc
Mp4BoxStco::Mp4BoxStco(){
    box_type = Mp4BoxTypeSTCO;
    entry_count = 0;
    total_offset = 0;
}

Mp4BoxStco::~Mp4BoxStco(){
    entries.clear();
}

int Mp4BoxStco::decode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::decode_header(buffer);
    
    entry_count = buffer->read_4bytes();
    
    if (entry_count) {
        entries.resize(entry_count);
        for (int i = 0 ; i < entry_count; i++) {
            entries[i] = buffer->read_4bytes();
        }
    }
    return 0;
}

int Mp4BoxStco::encode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::encode_header(buffer);
    buffer->write_4bytes(entry_count);
    for (int i = 0 ; i < entry_count; i++) {
        buffer->write_4bytes(entries[i]);
    }
    return 0;
}

void Mp4BoxStco::addEntry(uint32_t size){
    entry_count ++;
    total_offset += size;
    entries.push_back(total_offset);
}

//class stsz
Mp4BoxStsz::Mp4BoxStsz(){
    box_type = Mp4BoxTypeSTSZ;
    sample_size = 0;
    sample_count = 0;
}

Mp4BoxStsz::~Mp4BoxStsz(){
}

int Mp4BoxStsz::decode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::decode_header(buffer);
    
    sample_size = buffer->read_4bytes();
    sample_count = buffer->read_4bytes();
    
    if (sample_size == 0 && sample_count) {
        entries.resize(sample_count);
        for (int i = 0 ; i < sample_count; i++) {
            entries[i] = buffer->read_4bytes();
        }
    }
    return 0;
}

int Mp4BoxStsz::encode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::encode_header(buffer);
    
    buffer->write_4bytes(sample_size);
    buffer->write_4bytes(sample_count);
    
    for (int i = 0 ; i < sample_count; i++) {
        buffer->write_4bytes(entries[i]);
    }

    return 0;
}

void Mp4BoxStsz::addEntry(uint32_t size){
    sample_count ++;
    entries.push_back(size);
}

//class stss
Mp4BoxStss::Mp4BoxStss(){
    box_type = Mp4BoxTypeSTSS;
    entry_count = 0;
}

Mp4BoxStss::~Mp4BoxStss(){
    entries.clear();
}

int Mp4BoxStss::decode_header(ByteBuffer *buffer){
    
    Mp4BoxFull::decode_header(buffer);
    
    entry_count = buffer->read_4bytes();
    if (entry_count) {
        entries.resize(entry_count);
        for (int i = 0 ; i < entry_count; i++) {
            entries[i] = buffer->read_4bytes();
        }
    }
    return 0;
}

int Mp4BoxStss::encode_header(ByteBuffer *buffer){
    Mp4BoxFull::encode_header(buffer);
    
    buffer->write_4bytes(entry_count);
    for (int i = 0; i < entry_count; i++) {
        buffer->write_4bytes(entries.at(i));
    }
    
    return 0;
}

void Mp4BoxStss::addEntry(uint16_t frame_index){
    
    entry_count ++;
    entries.push_back(frame_index);
}


//class mdat
Mp4BoxMdat::Mp4BoxMdat(){
    box_type = Mp4BoxTypeMDAT;
    nb_audio = 0;
    nb_video = 0;
}

Mp4BoxMdat::~Mp4BoxMdat(){
    
}

int Mp4BoxMdat::decode_header(ByteBuffer *buffer){
    
    uint64_t left_size = box_size() - (buffer->cur_pos() - start_pos);
    buffer->skip(left_size);
    return 0;
}

int Mp4BoxMdat::encode_header(ByteBuffer *buffer){
    
    MP4BoxBase::encode_header(buffer);
    
    buffer->write_bytes(&vdata[0], nb_video);
    
    vdata.clear();
    return 0;
}

void Mp4BoxMdat::appendAudioData(uint8_t *data, uint32_t length){
    nb_audio += length;
    adata.insert(adata.end(), data, data + length);
}

void Mp4BoxMdat::appendVideoData(uint8_t *data, uint32_t length){
    nb_video += length;
    vdata.insert(vdata.end(), data, data + length);
}

//class free
Mp4BoxFree::Mp4BoxFree(){
    box_type = Mp4BoxTypeFREE;
}

Mp4BoxFree::~Mp4BoxFree(){
    
}

int Mp4BoxFree::decode_header(ByteBuffer *buffer){
    
    uint64_t left_size = box_size() - (buffer->cur_pos() - start_pos);
    buffer->skip(left_size);
    return 0;
}

//class uuid
Mp4BoxUUID::Mp4BoxUUID(){
    box_type = Mp4BoxTypeUUID;
}

Mp4BoxUUID::~Mp4BoxUUID(){
    
}

int Mp4BoxUUID::encode_header(ByteBuffer *buffer){
    
    MP4BoxBase::encode_header(buffer);
    buffer->write_zero(16);
    
    return 0;
}
