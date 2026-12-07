/* Two servers, each cycling idle -> recv -> work -> emit, able to abort back to idle.
 * stage0/stage1 are 0 idle, 1 recv, 2 work, 3 emit.
 */
byte stage0 = 0, stage1 = 0;
active proctype server0() {
    do
    /* Accept(0)  == stage0 = "idle" -> "recv" */
    :: atomic { stage0 == 0 -> stage0 = 1 }
    /* Process(0) == stage0 = "recv" -> "work" */
    :: atomic { stage0 == 1 -> stage0 = 2 }
    /* Send(0)    == stage0 = "work" -> "emit" */
    :: atomic { stage0 == 2 -> stage0 = 3 }
    /* Finish(0)  == stage0 = "emit" -> "idle" */
    :: atomic { stage0 == 3 -> stage0 = 0 }
    /* Abort(0)   == stage0 \in {"recv","work"} -> "idle". */
    :: atomic { (stage0 == 1 || stage0 == 2) -> stage0 = 0 }
    od
}
active proctype server1() {
    do
    /* Accept(1)  == stage1 = "idle" -> "recv" */
    :: atomic { stage1 == 0 -> stage1 = 1 }
    /* Process(1) == stage1 = "recv" -> "work" */
    :: atomic { stage1 == 1 -> stage1 = 2 }
    /* Send(1)    == stage1 = "work" -> "emit" */
    :: atomic { stage1 == 2 -> stage1 = 3 }
    /* Finish(1)  == stage1 = "emit" -> "idle" */
    :: atomic { stage1 == 3 -> stage1 = 0 }
    /* Abort(1)   == stage1 \in {"recv","work"} -> "idle". */
    :: atomic { (stage1 == 1 || stage1 == 2) -> stage1 = 0 }
    od
}
