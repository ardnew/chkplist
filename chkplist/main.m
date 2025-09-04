//
//  main.m
//  chkplist
//
//  Created by Andrew Shultzabarger on 2025-09-04.
//

#import <Foundation/Foundation.h>
#import <err.h>

@implementation NSString (C)

static const NSStringEncoding encoding = NSUTF8StringEncoding;

- (instancetype)init:(const char *)str {
    return (self = [self initWithCString:str encoding:encoding]);
}

- (const char *)str {
    return [self cStringUsingEncoding:encoding];
}

- (size_t)strlen {
    return [self lengthOfBytesUsingEncoding:encoding];
}

- (NSString *)path {
    return [[NSFileManager defaultManager]
        stringWithFileSystemRepresentation:[self str] length:[self strlen]];
}

@end

NSPropertyListSerialization *parse(NSInputStream *input, NSError **error) {
    [input open];

    id plist = [NSPropertyListSerialization propertyListWithStream:input
        options:NSPropertyListImmutable format:NULL error:error];

    [input close];

    return plist;
}

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        if (argc <= 1) {
            errx(EXIT_FAILURE, "usage:\n\t%s <path>\n", argv[0]);
        }

        NSString *s = [[NSString alloc] init:argv[1]];
        NSInputStream *input = [NSInputStream inputStreamWithFileAtPath:[s path]];

        if (!input) {
            errx(EXIT_FAILURE, "input stream with file at path: %s\n", argv[1]);
        }

        NSError *error;
        id plist = parse(input, &error);

        if (!plist) {
            errx(EXIT_FAILURE, "parse: %s\n", [[[error userInfo] description] str]);
        }
    }

    return EXIT_SUCCESS;
}
