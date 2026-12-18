static void fetchWeather(void){
 NSDictionary *ui=weatherUI();NSString *key=ui[@"caiyunKey"];NSArray *locs=ui[@"weatherLocations"];
 if(![key isKindOfClass:NSString.class]||!key.length||![locs isKindOfClass:NSArray.class]||!locs.count)return;
 static NSInteger serial;NSInteger thisSerial=++serial;NSMutableArray *result=[NSMutableArray arrayWithCapacity:locs.count];for(NSUInteger i=0;i<locs.count;i++)[result addObject:[NSNull null]];
 for(NSUInteger i=0;i<MIN((NSUInteger)3,locs.count);i++){
  NSDictionary *loc=locs[i];NSString *lat=[loc[@"lat"] description],*lon=[loc[@"lon"] description];if(!lat.length||!lon.length)continue;
  NSString *url=[NSString stringWithFormat:@"https://api.caiyunapp.com/v2.6/%@/%@,%@/weather?alert=true&dailysteps=1",key,lon,lat];
  NSURLSessionDataTask *task=[[NSURLSession sharedSession]dataTaskWithURL:[NSURL URLWithString:url] completionHandler:^(NSData *data,NSURLResponse *resp,NSError *err){
   if(err||!data||serial!=thisSerial)return;NSDictionary *json=[NSJSONSerialization JSONObjectWithData:data options:0 error:nil];NSDictionary *realtime=json[@"result"][@"realtime"];if(![realtime isKindOfClass:NSDictionary.class])return;
   NSString *sky=[realtime[@"skycon"] isKindOfClass:NSString.class]?realtime[@"skycon"]:@"CLEAR_DAY";NSDictionary *p=realtime[@"precipitation"],*local=[p isKindOfClass:NSDictionary.class]?p[@"local"]:nil;double intensity=[local[@"intensity"] doubleValue];NSInteger level=intensity<=0?0:intensity<2.5?1:intensity<10?2:3;
   NSDictionary *alert=json[@"result"][@"alert"];NSString *alertText=@"";if([alert isKindOfClass:NSDictionary.class]&&[alert[@"content"] isKindOfClass:NSArray.class]&&[alert[@"content"] count])alertText=[alert[@"content"] firstObject][@"title"]?:@"";
   NSDictionary *item=@{@"name":[loc[@"name"] description]?:@"地点",@"emoji":weatherEmoji(sky),@"intensity":@(level),@"rain":level?([NSString stringWithFormat:@"%@雨",level==1?@"小":level==2?@"中":@"大"]):@"",@"alert":alertText};
   @synchronized(result){result[i]=item;BOOL done=YES;for(id x in result)if(x==[NSNull null])done=NO;if(done){weatherData=[result mutableCopy];NSMutableDictionary *save=[ui mutableCopy];save[@"weatherCache"]=weatherData;save[@"weatherCacheAt"]=@(NSDate.date.timeIntervalSince1970);[save writeToFile:[UIROOT stringByAppendingPathComponent:@"ui.plist"] atomically:YES];dispatch_async(dispatch_get_main_queue(),^{[[NSNotificationCenter defaultCenter]postNotificationName:@"WSCWeatherUpdated" object:nil];});}}
  }];[task resume];
 }
 NSDictionary *cached=ui[@"weatherCache"];if([cached isKindOfClass:NSArray.class])weatherData=[cached mutableCopy];
}
