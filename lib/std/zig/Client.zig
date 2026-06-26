pub const Message = struct {
    pub const Header = extern struct {
        tag: Tag,
        /// Size of the body only; does not include this Header.
        bytes_len: u32,
    };

    pub const Tag = enum(u32) {
        /// Tells the compiler to shut down cleanly.
        /// No body.
        exit,
        /// Tells the compiler to detect changes in source files and update the
        /// affected output compilation artifacts.
        /// If one of the compilation artifacts is an executable that is
        /// running as a child process, the compiler will wait for it to exit
        /// before performing the update.
        /// No body.
        update,
        /// Tells the compiler to execute the executable as a child process.
        /// No body.
        run,
        /// Tells the compiler to detect changes in source files and update the
        /// affected output compilation artifacts.
        /// If one of the compilation artifacts is an executable that is
        /// running as a child process, the compiler will perform a hot code
        /// swap.
        /// No body.
        hot_update,
        /// Ask the test runner for metadata about all the unit tests that can
        /// be run. Server will respond with a `test_metadata` message.
        /// No body.
        query_test_metadata,
        /// Ask the test runner to run a particular test.
        /// The message body is a u32 test index.
        run_test,
        /// Ask the test runner to start fuzzing a set of tests forever or each for a given amount
        /// of iterations. After this is sent, the only allowed message is `new_fuzz_input`.
        ///
        /// The message body is:
        /// - a `std.Build.abi.fuzz.Flags`
        /// - a u32 index of which mmap file to take
        /// - If `Flags.mode == .limit`
        ///   - a u64 limit
        /// - a u32 number of tests followed by n elements of
        ///   - a u32 test name len.
        ///   - a test name with the above length
        start_fuzzing,
        /// The message body has the same format as in Server.
        new_fuzz_input,
        /// Ask the test runner to start reducing a crashing fuzz input. After this is sent, no
        /// other messages are allowed. The test runner is expected to be killed to finish.
        ///
        /// The message body is:
        /// - a u32 index of which mmap file to take
        /// - a u32 run number (to construct a unique seed)
        /// - a u32 length of the test name
        /// - a u32 length of the crashing input
        /// and is trailed by:
        /// - the test name
        /// - the crashing input
        /// - the metadata of the input in the remaining bytes, which is a multiple of four
        start_fuzzing_reduce,

        _,
    };

    comptime {
        const std = @import("std");
        std.debug.assert(@sizeOf(std.Build.abi.fuzz.Flags) == 1);
    }
};
