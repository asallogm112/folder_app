//
//  Mp4Codec.cpp
//  Folder
//
//  Created by chen on 2021/9/25.
//  Copyright © 2021 CJ. All rights reserved.
//

#include "Mp4Muxer.hpp"
#include "Mp4Boxes.hpp"

//class ByteBuffer
ByteBuffer::ByteBuffer(){
    position = 0;
    length = 0;
}

ByteBuffer::~ByteBuffer(){
    vdata.clear();
    fclose(fd);
}

int ByteBuffer::read_path(const char *path){
    
    FILE *fd = fopen(path, "rb");
    
    if (fd == NULL) {
        return -1;
    }
    this->fd = fd;
    
    fseek(fd, 0, SEEK_END);
    length = ftell(fd);
    fseek(fd, 0, SEEK_SET);
    
    length = 1024 * 20;
    
    uint8_t *bytes = (uint8_t *)malloc(length);
    memset(bytes, 0, length);
    
    uint32_t nb_read = (uint32_t)fread(bytes, 1, length, fd);
    
    vdata.insert(vdata.end(), bytes, bytes + nb_read);
    
    length = nb_read;
    
    return 0;
}

int ByteBuffer::write_path(const char *path){
    
    FILE *fd = fopen(path, "wb");
    
    if (fd == NULL) {
        return -1;
    }
    this->fd = fd;
    return 0;
}

//read
uint16_t ByteBuffer::read_2bytes(){
    
    if (vdata.size() < 2) {
        printf("std::out_of_range 2 ");
        return 0;
    }
    uint16_t value;
    
    uint8_t *p = (uint8_t *)&value;
    
    p[1] = vdata.at(0);
    p[0] = vdata.at(1);
    position += 2;
    vdata.erase(vdata.begin(),vdata.begin() + 2);
    return value;
}

uint32_t ByteBuffer::read_4bytes(){
    if (vdata.size() < 4) {
        printf("std::out_of_range 4");
        return 0;
    }
    uint32_t value;
    
    uint8_t *p = (uint8_t *)&value;
    
    p[3] = vdata.at(0);
    p[2] = vdata.at(1);
    p[1] = vdata.at(2);
    p[0] = vdata.at(3);
    position += 4;
    vdata.erase(vdata.begin(),vdata.begin() + 4);
    return value;
}

uint64_t ByteBuffer::read_8bytes(){
    if (vdata.size() < 8) {
        printf("std::out_of_range 8");
        return 0;
    }
    uint64_t value;
    uint8_t *p = (uint8_t *)&value;
    
    p[7] = vdata.at(0);
    p[6] = vdata.at(1);
    p[5] = vdata.at(2);
    p[4] = vdata.at(3);
    p[3] = vdata.at(4);
    p[2] = vdata.at(5);
    p[1] = vdata.at(6);
    p[0] = vdata.at(7);
    position += 8;
    
    vdata.erase(vdata.begin(),vdata.begin() + 8);
    return value;
}

uint8_t *ByteBuffer::read_bytes(uint32_t size){
    if (vdata.size() < size) {
        printf("std::out_of_range size");
        return 0;
    }
    uint8_t *bytes = (uint8_t *)malloc(size);
    
    memcpy(bytes, &vdata.at(0), size);
    free(bytes);
    
    position += size;
    vdata.erase(vdata.begin(),vdata.begin() + size);
    return bytes;
}

//write
void ByteBuffer::write_2bytes(uint16_t value){
    
    uint8_t *p = (uint8_t *)&value;
    
    vdata.push_back(p[1]);
    vdata.push_back(p[0]);
    length += 2;
    position += 2;
}

void ByteBuffer::write_4bytes(uint32_t value){
    
    uint8_t *p = (uint8_t *)&value;
    
    vdata.push_back(p[3]);
    vdata.push_back(p[2]);
    vdata.push_back(p[1]);
    vdata.push_back(p[0]);
    length += 4;
    position += 4;
}

void ByteBuffer::write_8bytes(uint64_t value){
    
    uint8_t *p = (uint8_t *)&value;
    
    vdata.push_back(p[7]);
    vdata.push_back(p[6]);
    vdata.push_back(p[5]);
    vdata.push_back(p[4]);
    vdata.push_back(p[3]);
    vdata.push_back(p[2]);
    vdata.push_back(p[1]);
    vdata.push_back(p[0]);
    length += 8;
    position += 8;
}

void ByteBuffer::write_bytes(uint8_t *bytes, size_t len){
    
    vdata.insert(vdata.end(), bytes, bytes + len);
    length += len;
    position += len;
}

void ByteBuffer::write_zero(size_t len){
    
    for (int i = 0; i < len; i++) {
        vdata.push_back(0);
    }
    length += len;
    position += len;
}

void ByteBuffer::update_size(uint64_t pos, uint32_t size){
    
    uint8_t *pi = (uint8_t *)&size;
    
    vdata.at(pos + 0) = pi[3];
    vdata.at(pos + 1) = pi[2];
    vdata.at(pos + 2) = pi[1];
    vdata.at(pos + 3) = pi[0];
}

uint64_t ByteBuffer::cur_pos(){
    
    return position;
}

uint64_t ByteBuffer::skip(size_t size){
    
    int64_t left = length - cur_pos();
    
    if(size > left){
        vdata.clear();
        position += size;
        return 0;
    }
    position += size;
    vdata.erase(vdata.begin(),vdata.begin() + size);
    return 0;
}

void ByteBuffer::finish(){
    fwrite(&vdata[0], 1, length, fd);
}
//---- end ByteBuffer ------

//class mp4 mux
Mp4Muxer:: Mp4Muxer(){
    
    buffer = new ByteBuffer;
    ftyp = new Mp4BoxFtyp;
    moov = new Mp4BoxMoov;
    mdat = new Mp4BoxMdat;
}

Mp4Muxer::~Mp4Muxer(){
}

int Mp4Muxer::demuxPath(const char *path){
    
    ByteBuffer buffer;
    buffer.read_path(path);
    
    std::vector<MP4BoxBase *> boxes;
    for (;;) {
        
        MP4BoxBase *box = MP4BoxBase::probe_box(&buffer);
        
        box->decode(&buffer);
        boxes.push_back(box);
        
        if(buffer.cur_pos() >= buffer.length || box == NULL){
            break;
        }
    }
    printf("demuxPath");
    return 0;
}

int Mp4Muxer::createPath(const char *path){
    
    buffer->write_path(path);
    
    return 0;
}

void Mp4Muxer::addAvcC(uint8_t *data, size_t length){
    
    Mp4BoxAvc1 *avc1 = moov->videoTrak->mdia->minf->stbl->stsd->avc1;
    if (avc1 == NULL) {
        avc1 = new Mp4BoxAvc1();
    }

    if (avc1->avcC->nb_data <= 0) {
        avc1->avcC->vdata.insert(avc1->avcC->vdata.end(), data, data + length);
        avc1->avcC->nb_data = length;
    }
}

//audio frame
void Mp4Muxer::addAudioFrame(uint8_t *bytes, uint32_t length){
    
    mdat->appendAudioData(bytes, length);
    this->addSample(moov->audioTrak, bytes, length);
}

//video frame
void Mp4Muxer::addVideoFrame(uint8_t *bytes, uint32_t length){
    
    mdat->appendVideoData(bytes, length);
    this->addSample(moov->videoTrak, bytes, length);
}

void Mp4Muxer::addVideoKeyFrame(uint8_t *bytes, uint32_t length, size_t frame_index){
    
    mdat->appendVideoData(bytes, length);
    
    this->addSample(moov->videoTrak, bytes, length);
    //stss
    Mp4BoxStss *stss = moov->videoTrak->mdia->minf->stbl->stss;
    stss->addEntry(frame_index);
    printf("addVideoKeyFrame frame_index : %zu ;;; \n ",frame_index);
}

void Mp4Muxer::addSample(Mp4BoxTrak *trak, uint8_t *bytes, uint32_t length){

    //stts
    Mp4BoxStts *stts = trak->mdia->minf->stbl->stts;
    
    Mp4BoxSttsEntry stts_entry;
    
    stts_entry.sample_count = 1;
    if (trak == moov->audioTrak) { //audio
        stts_entry.sample_count = 1;
        stts_entry.sample_delta = 1024;
    }else{
        stts_entry.sample_count = 1;
        stts_entry.sample_delta = 1/25.0 * 15360; //25 fps, mdhd->timescale 15360
    }
    stts->addEntry(stts_entry);
    
    //stsc
    Mp4BoxStsc *stsc = trak->mdia->minf->stbl->stsc;
    Mp4BoxStscEntry new_stsc_entry;
    
    stsc->addEntry(new_stsc_entry);
    
    //stco
    Mp4BoxStco *stco = trak->mdia->minf->stbl->stco;
    stco->addEntry(length);
    
    //stsz
    Mp4BoxStsz *stsz = trak->mdia->minf->stbl->stsz;
    stsz->addEntry(length);
}

void Mp4Muxer::finish(){
    
//    Mp4BoxTrak *audioTrak = moov->audioTrak;
    Mp4BoxTrak *videoTrak = moov->videoTrak;
    
    uint64_t duration = 0;
//    audio trak
//    Mp4BoxStts *audio_stts = audioTrak->mdia->minf->stbl->stts;
//    for (Mp4BoxSttsEntry entry : audio_stts->entries) {
//        duration += entry.sample_count * entry.sample_delta;
//    }
//    audioTrak->mdia->mdhd->duration = duration;
//    duration = duration / 44100.0 * 1000;
//    audioTrak->tkhd->duration = duration;
    
    duration = 0;
    //video trak
    Mp4BoxStts *video_stts = videoTrak->mdia->minf->stbl->stts;
    for (Mp4BoxSttsEntry entry : video_stts->entries) {
        duration += entry.sample_count * entry.sample_delta;
    }
    videoTrak->mdia->mdhd->duration = duration;
    duration = duration / 15360.0 * 1000;
    videoTrak->tkhd->duration = duration; //timescale : 1000
    
    moov->mvhd->duration = duration; //mvhd
    
    //encode begin...
    ftyp->encode(buffer); //ftyp
    
    moov->encode(buffer); //moov
    
    Mp4BoxStco *stsc = moov->videoTrak->mdia->minf->stbl->stco;
    uint64_t offset_from_0 = buffer->cur_pos();
    
    uint64_t update_index = stsc->start_pos + 8 + 1 + 3 + 4;
    for (int i = 0; i < stsc->entry_count; i++) {
        
        uint32_t co = (uint32_t)(stsc->entries[i] + offset_from_0);
        buffer->update_size(update_index, co);
        update_index += 4;
    }
    
    mdat->encode(buffer); //mdat
    
    buffer->finish();
}
