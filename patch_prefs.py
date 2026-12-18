#!/usr/bin/env python3
# 给 WSCSettings 注入 PSListController 推子页时会发送的兼容消息，避免 doesNotRecognizeSelector 闪退
import sys

ANCHOR = '-(id)initForContentSize:(CGSize)s{return [self initWithStyle:UITableViewStyleInsetGrouped];}'

BRIDGE = ANCHOR + '\n' + '\n'.join([
    '-(void)setSpecifier:(id)s{self.specifier=s;}',
    '-(void)setRootController:(id)c{}',
    '-(id)rootController{return nil;}',
    '-(void)setParentController:(id)c{}',
    '-(id)parentController{return nil;}',
    '-(void)setPreferenceValue:(id)v specifier:(id)s{}',
    '-(id)readPreferenceValue:(id)s{return nil;}',
    '-(void)viewWillAppear:(BOOL)a{[super viewWillAppear:a];[self.tableView reloadData];}',
])


def main(path='Prefs.m'):
    s = open(path, encoding='utf-8').read()
    if 'setRootController:' in s:
        print('already patched, skip')
        return 0
    if ANCHOR not in s:
        print('FATAL: anchor not found in ' + path)
        return 1
    open(path, 'w', encoding='utf-8').write(s.replace(ANCHOR, BRIDGE, 1))
    print('bridge methods injected into ' + path)
    return 0


if __name__ == '__main__':
    sys.exit(main(*sys.argv[1:]))
