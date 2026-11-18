from logretention import to_set

G = [{"logGroupName": "/aws/lambda/a"}, {"logGroupName": "/aws/lambda/b", "retentionInDays": 400},
     {"logGroupName": "/ecs/web"}]


def test_only_unset_groups():
    assert to_set(G, [""]) == ["/aws/lambda/a", "/ecs/web"]


def test_prefix_scopes():
    assert to_set(G, ["/ecs/"]) == ["/ecs/web"]
    assert to_set(G, ["/none/"]) == []


if __name__ == "__main__":
    test_only_unset_groups(); test_prefix_scopes(); print("ok")
