use lab3::{
    codec, Array, ChainHashTable, Format, HashTable, OpenHashTable, Probing, RBTree, Sequence,
    Serializable,
};

#[test]
fn empty_tree_key_roundtrip() {
    let mut tree = RBTree::new();
    assert!(tree.insert(""));
    tree.insert("with space");
    for format in [Format::Binary, Format::Text] {
        let mut bytes = Vec::new();
        tree.save(&mut bytes, format).unwrap();
        let mut loaded = RBTree::new();
        loaded.load(&mut bytes.as_slice(), format).unwrap();
        assert!(loaded.is_valid());
        assert_eq!(loaded.preorder(), tree.preorder());
    }
}

#[test]
fn json_grammar_and_unicode() {
    let mut a = Array::new();
    for token in ["garbage", "NaN", "+1", "01", "1.", "1e", "--1"] {
        let text = format!("{{\"Array\":[{token}]}}");
        assert!(a.load_text(&mut text.as_bytes()).is_err());
    }
    assert!(a
        .load_text(&mut "{\"Array\":[\"a\nb\"]}".as_bytes())
        .is_err());
    a.load_text(&mut r#"{"Array":["\ud83d\ude00", -1.2e+3, 0]}"#.as_bytes())
        .unwrap();
    assert_eq!(a.values(), ["😀", "-1.2e+3", "0"]);
}

#[test]
fn writer_limit_and_string_boundaries() {
    let oversized = "x".repeat((1 << 26) + 1);
    let mut bytes = Vec::new();
    assert!(codec::write_string(&mut bytes, &oversized).is_err());
    assert_eq!(bytes, Vec::<u8>::new());
    let mut a = Array::new();
    for value in ["", "a b", "a", "b", "x\0y"] {
        a.push_back(value);
    }
    for format in [Format::Binary, Format::Text] {
        let mut bytes = Vec::new();
        a.save(&mut bytes, format).unwrap();
        let mut loaded = Array::new();
        loaded.load(&mut bytes.as_slice(), format).unwrap();
        assert_eq!(loaded.values(), a.values());
    }
}

#[test]
fn truncated_hash_preserves_content() {
    let makers: [fn() -> Box<dyn HashTable>; 3] = [
        || Box::new(ChainHashTable::new()),
        || Box::new(OpenHashTable::new(Probing::Linear, 11)),
        || Box::new(OpenHashTable::new(Probing::Double, 11)),
    ];
    for make in makers {
        let mut source = make();
        source.put("new", "value");
        let mut bytes = Vec::new();
        source.save_binary(&mut bytes).unwrap();
        for cut in 0..bytes.len() {
            let mut target = make();
            target.put("old", "kept");
            assert!(target.load_binary(&mut &bytes[..cut]).is_err());
            assert_eq!(target.length(), 1);
            assert_eq!(target.get("old"), Some("kept"));
        }
    }
}
