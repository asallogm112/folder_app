//
//  SearchViewController.m
//  Folder
//
//  Created by chen on 2020/8/27.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "SearchViewController.h"

@interface SearchViewController ()<UICollectionViewDataSource,UITableViewDelegate,UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UITextField *text_field;

@end

@implementation SearchViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    
    [self.text_field becomeFirstResponder];
}
 
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return 0;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    return nil;
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    
    [textField resignFirstResponder];
    return YES;
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:NO];
}

@end
