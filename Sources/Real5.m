for(NSDictionary *l in [ls subarrayWithRange:NSMakeRange(0,MIN((NSUInteger)3,ls.count))]){NSString *lat=[l[@"lat"] description],*lon=[l[@"lon"] description];
if(!lat.length||!lon.length)continue;
NSString *url=[NSString stringWithFormat:@"https://api.caiyunapp.com/v2.6/%@/%@,%@/weather?alert=true&dailysteps=1",key,lon,lat];
