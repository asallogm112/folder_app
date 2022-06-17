//
//  LiveStreamChatPanelCell.m
//  Folder
//
//  Created by chen on 2022/6/14.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "LiveStreamChatPanelCell.h"
#import "SDWebImage.h"
#import "LiveStreamChatCell.h"
#import "IMClient.h"

@interface LiveStreamChatPanelCell ()<UITableViewDataSource,UITableViewDelegate,IMClientDelegate>
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UIButton *follow_btn;
@property (weak, nonatomic) IBOutlet UIButton *online_btn;

@end

@implementation LiveStreamChatPanelCell

- (void)awakeFromNib {
    [super awakeFromNib];
    //1.15.178.239
    [self.tableview registerNib:[UINib nibWithNibName:@"LiveStreamChatCell" bundle:nil] forCellReuseIdentifier:@"LiveStreamChatCell"];
    
    self.tableview.estimatedRowHeight = 55;
    
    [IMClient.sharedClient addDelegate:self];
}

-(void)setInfo_dic:(NSDictionary *)info_dic{
    _info_dic = info_dic;
    
    NSDictionary *avatar_dic = _info_dic[@"avatar_image"];
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]]];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return 0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    LiveStreamChatCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LiveStreamChatCell"];
    
    return cell;
}


- (IBAction)show_goods_list:(id)sender {
}

- (IBAction)show_more:(id)sender {
}

- (IBAction)do_follow:(id)sender {
}

- (IBAction)send_msg:(id)sender {
}

-(void)didReceivePacket:(AbstractPacket *)packet packetType:(PacketType)packetType{
    
}
@end
