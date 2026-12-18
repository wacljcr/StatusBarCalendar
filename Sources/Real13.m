l.text=[NSString stringWithFormat:@"%d",r*7+c+1];
l.textAlignment=1;
l.font=[UIFont systemFontOfSize:13];
[self addSubview:l];
}y+=165;
struct statfs s;
if(statfs("/var/mobile",&s)==0){double total=(double)s.f_blocks*s.f_bsize/1073741824.,free=(double)s.f_bavail*s.f_bsize/1073741824.;
double pct=total?(total-free)/total:0;
UILabel *d=[[UILabel alloc]initWithFrame:CGRectMake(10,y,w-20,18)];
