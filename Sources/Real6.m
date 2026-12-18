[[[NSURLSession sharedSession]dataTaskWithURL:[NSURL URLWithString:url] completionHandler:^(NSData *data,NSURLResponse *r,NSError *e){if(e||!data)return;
NSDictionary *j=[NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
NSDictionary *rt=j[@"result"][@"realtime"];
if(![rt isKindOfClass:NSDictionary.class])return;
double rain=[rt[@"precipitation"][@"local"][@"intensity"] doubleValue];
NSInteger lv=rain<=0?0:rain<2.5?1:rain<10?2:3;
