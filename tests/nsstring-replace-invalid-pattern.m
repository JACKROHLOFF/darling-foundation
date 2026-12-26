// Copyright (C) 2026 Lubos Dolezel
//
// Replacing with NSRegularExpressionSearch and a pattern that isn't a regular expression replaces nothing and doesn't raise, as searching with it finds
// nothing. Expected results: NSMutableString in swift-corelibs-foundation, where no expression means 0 replacements. macOS 27.3 does the same.
// Build: clang -framework Foundation nsstring-replace-invalid-pattern.m
#import <Foundation/Foundation.h>
#include <stdio.h>

static int failures;
#define EXPECT(c) do { if (!(c)) { printf("FAIL %d: %s\n", __LINE__, #c); failures++; } } while (0)

int main(void) {
    @autoreleasepool {
        for (NSString *pattern in @[ @"(", @"[a", @"a{2,1}", @"*" ]) {
            NSError *error = nil;
            EXPECT([NSRegularExpression regularExpressionWithPattern: pattern options: 0 error: &error] == nil && error != nil);
            for (int turn = 0; turn < 2; turn++) { // expressions are cached: the second time isn't the first
                NSMutableString *text = [NSMutableString stringWithString: @"a(b[a*c"];
                NSUInteger count = NSNotFound;
                @try {
                    count = [text replaceOccurrencesOfString: pattern withString: @"-" options: NSRegularExpressionSearch range: NSMakeRange(0, [text length])];
                } @catch (NSException *exception) {
                    printf("%s: %s\n", [pattern UTF8String], [[exception reason] UTF8String]);
                }
                EXPECT(count == 0 && [text isEqual: @"a(b[a*c"]);
            }
        }
        // A pattern that can be read goes on working, also the second time.
        for (int turn = 0; turn < 2; turn++) {
            NSMutableString *text = [NSMutableString stringWithString: @"a1b22c"];
            EXPECT([text replaceOccurrencesOfString: @"[0-9]+" withString: @"-" options: NSRegularExpressionSearch range: NSMakeRange(0, [text length])] == 2);
            EXPECT([text isEqual: @"a-b-c"]);
        }
    }
    if (failures == 0)
        puts("PASS nsstring-replace-invalid-pattern");
    return failures != 0;
}
