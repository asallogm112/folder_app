//
//  Mp4Boxes.hpp
//  Folder
//
//  Created by chen on 2021/9/26.
//  Copyright © 2021 CJ. All rights reserved.
//

#ifndef Mp4Boxes_hpp
#define Mp4Boxes_hpp

#include <stdio.h>
#include <vector>

enum Mp4BoxType
{
    Mp4BoxTypeForbidden = 0x00,
    
    Mp4BoxTypeUUID = 0x75756964, // 'uuid'
    Mp4BoxTypeFTYP = 0x66747970, // 'ftyp'
    Mp4BoxTypeMDAT = 0x6d646174, // 'mdat'
    Mp4BoxTypeFREE = 0x66726565, // 'free'
    Mp4BoxTypeSKIP = 0x736b6970, // 'skip'
    Mp4BoxTypeMOOV = 0x6d6f6f76, // 'moov'
    Mp4BoxTypeMVHD = 0x6d766864, // 'mvhd'
    Mp4BoxTypeTRAK = 0x7472616b, // 'trak'
    Mp4BoxTypeTKHD = 0x746b6864, // 'tkhd'
    Mp4BoxTypeEDTS = 0x65647473, // 'edts'
    Mp4BoxTypeELST = 0x656c7374, // 'elst'
    Mp4BoxTypeMDIA = 0x6d646961, // 'mdia'
    Mp4BoxTypeMDHD = 0x6d646864, // 'mdhd'
    Mp4BoxTypeHDLR = 0x68646c72, // 'hdlr'
    Mp4BoxTypeMINF = 0x6d696e66, // 'minf'
    Mp4BoxTypeVMHD = 0x766d6864, // 'vmhd'
    Mp4BoxTypeSMHD = 0x736d6864, // 'smhd'
    Mp4BoxTypeDINF = 0x64696e66, // 'dinf'
    Mp4BoxTypeURL  = 0x75726c20, // 'url '
    Mp4BoxTypeURN  = 0x75726e20, // 'urn '
    Mp4BoxTypeDREF = 0x64726566, // 'dref'
    Mp4BoxTypeSTBL = 0x7374626c, // 'stbl'
    Mp4BoxTypeSTSD = 0x73747364, // 'stsd'
    Mp4BoxTypeSTTS = 0x73747473, // 'stts'
    Mp4BoxTypeCTTS = 0x63747473, // 'ctts'
    Mp4BoxTypeSTSS = 0x73747373, // 'stss'
    Mp4BoxTypeSTSC = 0x73747363, // 'stsc'
    Mp4BoxTypeSTCO = 0x7374636f, // 'stco'
    Mp4BoxTypeCO64 = 0x636f3634, // 'co64'
    Mp4BoxTypeSTSZ = 0x7374737a, // 'stsz'
    Mp4BoxTypeSTZ2 = 0x73747a32, // 'stz2'
    Mp4BoxTypeAVC1 = 0x61766331, // 'avc1'
    Mp4BoxTypeAVCC = 0x61766343, // 'avcC'
    Mp4BoxTypeMP4A = 0x6d703461, // 'mp4a'
    Mp4BoxTypeESDS = 0x65736473, // 'esds'
    Mp4BoxTypeUDTA = 0x75647461, // 'udta'
    Mp4BoxTypeMVEX = 0x6d766578, // 'mvex'
    Mp4BoxTypeTREX = 0x74726578, // 'trex'
    Mp4BoxTypePASP = 0x70617370, // 'pasp'
    Mp4BoxTypeSTYP = 0x73747970, // 'styp'
    Mp4BoxTypeMOOF = 0x6d6f6f66, // 'moof'
    Mp4BoxTypeMFHD = 0x6d666864, // 'mfhd'
    Mp4BoxTypeTRAF = 0x74726166, // 'traf'
    Mp4BoxTypeTFHD = 0x74666864, // 'tfhd'
    Mp4BoxTypeTFDT = 0x74666474, // 'tfdt'
    Mp4BoxTypeTRUN = 0x7472756e, // 'trun'
    Mp4BoxTypeSIDX = 0x73696478, // 'sidx'
};

enum Mp4BoxBrand
{
    Mp4BoxBrandForbidden = 0x00,
    Mp4BoxBrandISOM = 0x69736f6d, // 'isom'
    Mp4BoxBrandISO2 = 0x69736f32, // 'iso2'
    Mp4BoxBrandAVC1 = 0x61766331, // 'avc1'
    Mp4BoxBrandMP41 = 0x6d703431, // 'mp41'
    Mp4BoxBrandISO5 = 0x69736f35, // 'iso5'
    Mp4BoxBrandISO6 = 0x69736f36, // 'iso6'
    Mp4BoxBrandMP42 = 0x6d703432, // 'mp42'
    Mp4BoxBrandDASH = 0x64617368, // 'dash'
    Mp4BoxBrandMSDH = 0x6d736468, // 'msdh'
    Mp4BoxBrandMSIX = 0x6d736978, // 'msix'
};

class ByteBuffer;

//class MP4BoxBase
class MP4BoxBase{
    
public:
    uint32_t small_size;
    uint64_t large_size;
    uint64_t start_pos;
    uint32_t nb_header;
    
    enum Mp4BoxType box_type;
    std::vector<MP4BoxBase *> boxes;
    
public:
    MP4BoxBase();
    ~MP4BoxBase();
    
    //decode
    virtual int decode(ByteBuffer *buffer);
    virtual int decode_header(ByteBuffer *buffer);
    virtual int decode_boxes(ByteBuffer *buffer);
    
    //encode
    virtual int encode(ByteBuffer *buffer);
    virtual int encode_header(ByteBuffer *buffer);
    virtual int encode_boxes(ByteBuffer *buffer);
    
public:
    static MP4BoxBase* probe_box(ByteBuffer *buffer);
    
public:
    virtual size_t box_size();
};
//--- end base ---

//class full box
class Mp4BoxFull : public MP4BoxBase {
    
public:
    uint16_t version;
    int32_t flag;
    
public:
    
    Mp4BoxFull();
    ~Mp4BoxFull();
    
    int decode_header(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
};

//class ftyp
class Mp4BoxFtyp : public MP4BoxBase {
    
private:
    uint32_t minor_version;
    Mp4BoxBrand major_brand;
    std::vector<Mp4BoxBrand> compatible_brands;

public:
    Mp4BoxFtyp();
    ~Mp4BoxFtyp();
    
    int decode_header(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
};

class Mp4BoxTrak;
class Mp4BoxMvhd;

//class moov
class Mp4BoxMoov: public MP4BoxBase {

public:
    Mp4BoxMvhd *mvhd;
    Mp4BoxTrak *audioTrak;
    Mp4BoxTrak *videoTrak;
    
public:
    Mp4BoxMoov();
    ~Mp4BoxMoov();
    
    int encode_boxes(ByteBuffer *buffer);
    int decode_boxes(ByteBuffer *buffer);
};

//class mvhd
class Mp4BoxMvhd: public Mp4BoxFull {
    
public:
    uint64_t creation_time;
    uint64_t modification_time;

    uint32_t timescale;
    uint64_t duration;

    uint32_t rate;
    
    uint16_t volume;
    uint16_t reserved0;
    uint64_t reserved1;
    
    int32_t matrix[9];
    uint32_t pre_defined[6];
    uint32_t next_track_ID;
    
public:
    Mp4BoxMvhd();
    ~Mp4BoxMvhd();
    
    int decode_header(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
};

class Mp4BoxTkhd;
class Mp4BoxMdia;

//class trak
class Mp4BoxTrak: public MP4BoxBase {
    
public:
    Mp4BoxTkhd *tkhd;
    Mp4BoxMdia *mdia;
    
public:
    Mp4BoxTrak();
    ~Mp4BoxTrak();
    
    int encode_boxes(ByteBuffer *buffer);
    int decode_boxes(ByteBuffer *buffer);
};

//class tkhd
class Mp4BoxTkhd: public Mp4BoxFull {
    
public:
    
    uint64_t creation_time;
    uint64_t modification_time;
    uint32_t track_ID;
    uint64_t duration;
    
    uint32_t width;
    uint32_t height;
public:
    Mp4BoxTkhd();
    ~Mp4BoxTkhd();
    
    int decode_header(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
};

class Mp4BoxMdhd;
class Mp4BoxMinf;

//class mdia
class Mp4BoxMdia: public MP4BoxBase {
  
public:
    Mp4BoxMdhd *mdhd;
    Mp4BoxMinf *minf;
    
public:
    Mp4BoxMdia();
    ~Mp4BoxMdia();
    int encode_boxes(ByteBuffer *buffer);
    int decode_boxes(ByteBuffer *buffer);
};

//class mdhd
class Mp4BoxMdhd: public Mp4BoxFull {
    
public:
    uint64_t creation_time;
    uint64_t modification_time;
    uint32_t timescale;
    uint64_t duration;
    
    uint16_t language;
    uint16_t quality;
    
public:
    Mp4BoxMdhd();
    ~Mp4BoxMdhd();
    
    int decode_header(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
};

class Mp4BoxStbl;
//class minf
class Mp4BoxMinf: public MP4BoxBase {
 
public:
    Mp4BoxStbl *stbl;
    
public:
    Mp4BoxMinf();
    ~Mp4BoxMinf();
    int encode_boxes(ByteBuffer *buffer);
    int decode_boxes(ByteBuffer *buffer);
};

class Mp4BoxStsd;
class Mp4BoxStts;
class Mp4BoxStsc;
class Mp4BoxStco;
class Mp4BoxStsz;
class Mp4BoxStss;

//class stbl
class Mp4BoxStbl: public MP4BoxBase {
    
public:
    Mp4BoxStsd *stsd;
    Mp4BoxStts *stts;
    Mp4BoxStsc *stsc;
    Mp4BoxStco *stco;
    Mp4BoxStsz *stsz;
    Mp4BoxStss *stss;
    
public:
    Mp4BoxStbl();
    ~Mp4BoxStbl();
    int encode_boxes(ByteBuffer *buffer);
    int decode_boxes(ByteBuffer *buffer);
};

class Mp4BoxAvc1;
class Mp4BoxMp4a;

//class stsd
class Mp4BoxStsd: public Mp4BoxFull {
    
public:
    Mp4BoxAvc1 *avc1;
    Mp4BoxMp4a *mp4a;
    uint32_t entry_count;
    
public:
    Mp4BoxStsd();
    ~Mp4BoxStsd();
    
    int decode_header(ByteBuffer *buffer);
    int decode_boxes(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
    int encode_boxes(ByteBuffer *buffer);
};

class Mp4BoxAvcC;

//class avc1
class Mp4BoxAvc1: public Mp4BoxFull {

public:
    Mp4BoxAvcC *avcC;

public:
    uint16_t pre_defined0;
    uint16_t reserved0;
    uint32_t pre_defined1[3];
    
    uint16_t width;
    uint16_t height;
    uint32_t horizresolution;
    uint32_t vertresolution;
    uint32_t reserved1;
    
    uint16_t frame_count;
    char compressorname[32];
    
    uint16_t depth;
    int16_t pre_defined2;
    
public:
    Mp4BoxAvc1();
    ~Mp4BoxAvc1();
    
    int decode_header(ByteBuffer *buffer);
    int decode_boxes(ByteBuffer *buffer);
    
    int encode_header(ByteBuffer *buffer);
    int encode_boxes(ByteBuffer *buffer);

};

//class avcC
class Mp4BoxAvcC : public MP4BoxBase{

public:
    uint16_t nb_data;
    std::vector<uint8_t> vdata;
    
public:
    Mp4BoxAvcC();
    ~Mp4BoxAvcC();
    
    int decode_header(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
};

class Mp4BoxEsds;
//class mp4a
class Mp4BoxMp4a : public Mp4BoxFull{

public:
    Mp4BoxEsds *esds;
    
public:
    uint32_t data_reference_index;
    uint32_t reserved;
    uint32_t reserved2;
    uint32_t channel_count;
    uint32_t sample_size;
    uint32_t pre_defined;
    uint32_t sample_rate;

public:
    Mp4BoxMp4a();
    ~Mp4BoxMp4a();
    
    int decode_header(ByteBuffer *buffer);
    int decode_boxes(ByteBuffer *buffer);

    int encode_header(ByteBuffer *buffer);
};

//class mp4a -> esds
class Mp4BoxEsds : public Mp4BoxFull {
    
public:
    std::vector<char> asc;

public:
    Mp4BoxEsds();
    ~Mp4BoxEsds();
    
    int decode_header(ByteBuffer *buffer);
};

//class stts entry
class Mp4BoxSttsEntry {

public:
    uint32_t sample_count;
    uint32_t sample_delta;
    
public:
    Mp4BoxSttsEntry();
    ~Mp4BoxSttsEntry();
};

//class stts
class Mp4BoxStts: public Mp4BoxFull {
   
public:
    uint32_t entry_count;
    std::vector<Mp4BoxSttsEntry> entries;
    
public:
    Mp4BoxStts();
    ~Mp4BoxStts();
    
    int decode_header(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
    
    void addEntry(Mp4BoxSttsEntry entry);
};

//class stsc entry
class Mp4BoxStscEntry {

public:
    uint32_t first_chunk;
    uint16_t samples_per_chunk;
    uint16_t index;
    
    Mp4BoxStscEntry();
    ~Mp4BoxStscEntry();
};

//class stsc
class Mp4BoxStsc: public Mp4BoxFull {
    
public:
    uint32_t entry_count;
    std::vector<Mp4BoxStscEntry> entries;
    
public:
    Mp4BoxStsc();
    ~Mp4BoxStsc();
    
    int decode_header(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
    
    void addEntry(Mp4BoxStscEntry entry);
};

//class stsc
class Mp4BoxStco: public Mp4BoxFull {
    
public:
    uint32_t entry_count;
    uint32_t total_offset;
    std::vector<uint32_t> entries;
    
public:
    Mp4BoxStco();
    ~Mp4BoxStco();
    
    int decode_header(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
    
    void addEntry(uint32_t size);
};

//class stsz
class Mp4BoxStsz: public Mp4BoxFull {

public:
    uint32_t sample_size;
    uint32_t sample_count;
    
    std::vector<uint32_t> entries;
    
public:
    Mp4BoxStsz();
    ~Mp4BoxStsz();
    
    int decode_header(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
    
    void addEntry(uint32_t size);
};

//class stss
class Mp4BoxStss: public Mp4BoxFull {
    
    uint32_t entry_count;
    std::vector<uint32_t> entries;
    
public:
    Mp4BoxStss();
    ~Mp4BoxStss();
    
    int decode_header(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
    
    void addEntry(uint16_t frame_index);
};


//class mdat
class Mp4BoxMdat: public MP4BoxBase{
    
public:
    uint64_t nb_audio;
    std::vector<uint8_t> adata;
    
    uint64_t nb_video;
    std::vector<uint8_t> vdata;
    
public:
    Mp4BoxMdat();
    ~Mp4BoxMdat();
    
    int decode_header(ByteBuffer *buffer);
    int encode_header(ByteBuffer *buffer);
    
    void appendAudioData(uint8_t *data, uint32_t length);
    void appendVideoData(uint8_t *data, uint32_t length);
};

//class free
class Mp4BoxFree: public MP4BoxBase{
    
public:
    Mp4BoxFree();
    ~Mp4BoxFree();
    
    int decode_header(ByteBuffer *buffer);
};

//class uuid
class Mp4BoxUUID: public MP4BoxBase{
    
public:
    Mp4BoxUUID();
    ~Mp4BoxUUID();
    
    int encode_header(ByteBuffer *buffer);
};
#endif /* Mp4Boxes_hpp */
