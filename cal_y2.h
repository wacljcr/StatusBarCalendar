static UILabel *leftLabel(UIView *v,CGRect r,NSString *s,CGFloat z,UIColor *c){UILabel *l=[[UILabel alloc]initWithFrame:r];l.text=s;l.textAlignment=NSTextAlignmentLeft;l.font=[UIFont systemFontOfSize:z weight:UIFontWeightRegular];l.textColor=c;l.lineBreakMode=NSLineBreakByTruncatingTail;[v addSubview:l];return l;}
static NSString *lunar(NSDate *date){
 static NSCalendar *c;static NSArray *a;static dispatch_once_t once;dispatch_once(&once,^{c=[[NSCalendar alloc]initWithCalendarIdentifier:NSCalendarIdentifierChinese];a=[@"初一 初二 初三 初四 初五 初六 初七 初八 初九 初十 十一 十二 十三 十四 十五 十六 十七 十八 十九 二十 廿一 廿二 廿三 廿四 廿五 廿六 廿七 廿八 廿九 三十" componentsSeparatedByString:@" "];});
 NSDateComponents *p=[c components:NSCalendarUnitMonth|NSCalendarUnitDay fromDate:date];if(p.day==1){NSString *m=[@"正二三四五六七八九十冬腊" substringWithRange:NSMakeRange(p.month-1,1)];return [NSString stringWithFormat:@"%@%@月",p.isLeapMonth?@"闰":@"",m];}return a[p.day-1];
}
static double gDiskTotal,gDiskUsed;
static NSMutableArray *weatherData;
static UIColor *weatherColor(NSInteger intensity){if(intensity<=0)return UIColor.whiteColor;if(intensity==1)return UIColor.systemBlueColor;if(intensity==2)return UIColor.systemRedColor;return UIColor.systemOrangeColor;}
static NSString *weatherEmoji(NSString *sky){if([sky containsString:@"snow"]||[sky containsString:@"ice"])return @"❄️";if([sky containsString:@"rain"]||[sky containsString:@"shower"])return @"🌧️";if([sky containsString:@"cloudy"]||[sky containsString:@"cloud"])return @"☁️";return @"☀️";}
static void readDisk(void){gDiskTotal=0;gDiskUsed=0;struct statvfs v;if(statvfs("/var/mobile",&v)!=0)return;unsigned long long total=(unsigned long long)v.f_blocks*v.f_frsize,free=(unsigned long long)v.f_bavail*v.f_frsize;if(!total||free>total)return;gDiskTotal=(double)total/1073741824.0;gDiskUsed=(double)(total-free)/1073741824.0;}
static NSDictionary *weatherUI(void){return [NSDictionary dictionaryWithContentsOfFile:[UIROOT stringByAppendingPathComponent:@"ui.plist"]]?:@{};}
